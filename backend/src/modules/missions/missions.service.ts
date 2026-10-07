import type { Difficulty, MissionAssignment, Prisma, ProofType } from "@prisma/client";
import { audit } from "../../lib/audit";
import { getBoolean, getLevelConfig, getNumber, xpForDifficulty } from "../../lib/config";
import { AppError } from "../../lib/errors";
import { distanceMeters } from "../../lib/geo";
import { reviewMissionText } from "../../lib/moderation";
import { prisma } from "../../lib/prisma";
import { progressFromTotalXp } from "../../lib/xp";
import { awardAchievements } from "../achievements/achievements.service";
import { pickChallenge, type PlaceSlug } from "../../lib/challenges";
import type { AppLocale } from "../../lib/locale";
import { getActiveMentor } from "../mentor/mentor.service";
import { notifyUser } from "../../lib/notify";
import { getProfile } from "../users/users.service";

const missionInclude = { category: true } satisfies Prisma.MissionInclude;

type MissionWithCategory = Prisma.MissionGetPayload<{ include: typeof missionInclude }>;
type AssignmentWithMission = MissionAssignment & { mission: MissionWithCategory };

function proofFlags(proofType: ProofType) {
  return {
    requiresPhoto: proofType === "PHOTO" || proofType === "PHOTO_GPS",
    requiresGps: proofType === "GPS" || proofType === "PHOTO_GPS",
  };
}

function isSafeMedia(url: string) {
  if (url.startsWith("/uploads/")) return true;
  try {
    const parsed = new URL(url);
    return parsed.protocol === "https:" || parsed.protocol === "http:";
  } catch {
    return false;
  }
}

type MissionStats = { completionsCount: number; averageRating: number | null; ratingCount: number };

export async function toMissionDto(
  mission: MissionWithCategory,
  assignment?: MissionAssignment | null,
  stats?: MissionStats,
) {
  const xp =
    mission.source === "SYSTEM" ? await xpForDifficulty(mission.difficulty, mission.xpReward) : mission.xpReward;
  const hasPin = mission.latitude != null && mission.longitude != null;

  return {
    id: mission.id,
    assignmentId: assignment?.id ?? null,
    code: mission.code,
    label: `MISSÃO #${mission.code}`,
    title: mission.title,
    description: mission.description,
    category: {
      slug: mission.category.slug,
      name: mission.category.name,
      icon: mission.category.icon,
    },
    difficulty: mission.difficulty,
    estimatedMinutes: mission.estimatedMinutes,
    xpReward: xp,
    proofType: mission.proofType,
    requiresPhoto: mission.requiresPhoto,
    requiresGps: mission.requiresGps,
    location:
      hasPin || mission.locationLabel
        ? {
            latitude: mission.latitude,
            longitude: mission.longitude,
            radiusMeters: mission.radiusMeters,
            label: mission.locationLabel,
          }
        : null,
    source: mission.source,
    isMentorChallenge: mission.isMentorChallenge,
    rules: mission.rules,
    status: mission.status,
    assignmentStatus: assignment?.status ?? null,
    reviewStatus: assignment?.reviewStatus ?? null,
    expiresAt: assignment?.expiresAt ?? null,
    offeredAt: assignment?.offeredAt ?? null,
    completionsCount: stats?.completionsCount ?? 0,
    averageRating: stats?.averageRating ?? null,
    ratingCount: stats?.ratingCount ?? 0,
  };
}

async function penalizeExpired(userId: string, xpReward: number) {
  const penalty = Math.max(20, xpReward);
  const { base, step } = await getLevelConfig();
  const user = await prisma.user.findUniqueOrThrow({ where: { id: userId } });
  const nextXp = Math.max(0, user.xp - penalty);
  const progress = progressFromTotalXp(nextXp, base, step);
  await prisma.user.update({
    where: { id: userId },
    data: { xp: nextXp, level: progress.level },
  });
  return penalty;
}

async function expireIfNeeded(assignment: AssignmentWithMission) {
  if (assignment.reviewStatus === "PENDING") return false;
  if (
    assignment.status === "ACCEPTED" &&
    assignment.expiresAt &&
    assignment.expiresAt.getTime() < Date.now()
  ) {
    await prisma.missionAssignment.update({ where: { id: assignment.id }, data: { status: "EXPIRED" } });
    const lost = await penalizeExpired(assignment.userId, assignment.mission.xpReward);
    audit({
      userId: assignment.userId,
      action: "MISSION_EXPIRED",
      entity: "MissionAssignment",
      entityId: assignment.id,
      metadata: { xpLost: lost },
    });
    return true;
  }
  return false;
}

export async function listOpenAssignments(userId: string) {
  const rows = await prisma.missionAssignment.findMany({
    where: { userId, status: { in: ["OFFERED", "ACCEPTED"] } },
    include: { mission: { include: missionInclude } },
    orderBy: { offeredAt: "desc" },
  });
  const open = [];
  for (const row of rows) {
    const expired = await expireIfNeeded(row);
    if (!expired) open.push(row);
  }
  return open;
}

export async function getOpenAssignment(userId: string) {
  const open = await listOpenAssignments(userId);
  return open[0] ?? null;
}

async function findCandidates(filters: {
  categoryIds: string[];
  doneIds: string[];
  locationEnabled: boolean;
  minutes?: number;
  difficulty?: Difficulty | null;
  allowVideo: boolean;
}) {
  return prisma.mission.findMany({
    where: {
      status: "ACTIVE",
      id: filters.doneIds.length ? { notIn: filters.doneIds } : undefined,
      categoryId: filters.categoryIds.length ? { in: filters.categoryIds } : undefined,
      requiresGps: filters.locationEnabled ? undefined : false,
      estimatedMinutes: filters.minutes ? { lte: filters.minutes } : undefined,
      difficulty: filters.difficulty ?? undefined,
      proofType: filters.allowVideo ? undefined : { not: "VIDEO" },
    },
    include: missionInclude,
  });
}

export async function offerRandom(userId: string) {
  const preference = await prisma.userPreference.findUnique({
    where: { userId },
    include: { categories: true },
  });
  const completed = await prisma.missionCompletion.findMany({
    where: { userId },
    select: { missionId: true },
  });
  const doneIds = completed.map((item) => item.missionId);
  const categoryIds = preference?.categories.map((item) => item.categoryId) ?? [];
  const locationEnabled = preference?.locationEnabled ?? false;
  const allowVideo = await getBoolean("video_proof_enabled", false);

  const attempts: Array<Parameters<typeof findCandidates>[0]> = [
    {
      categoryIds,
      doneIds,
      locationEnabled,
      minutes: preference?.availableMinutes,
      difficulty: preference?.difficulty,
      allowVideo,
    },
    { categoryIds, doneIds, locationEnabled, allowVideo },
    { categoryIds: [], doneIds, locationEnabled, allowVideo },
    { categoryIds: [], doneIds: [], locationEnabled, allowVideo },
  ];

  let missions: MissionWithCategory[] = [];
  for (const attempt of attempts) {
    missions = await findCandidates(attempt);
    if (missions.length > 0) break;
  }

  if (missions.length === 0) {
    throw new AppError(404, "NO_MISSION", "Nenhuma missão disponível com as preferências atuais.");
  }

  const picked = missions[Math.floor(Math.random() * missions.length)];
  const assignment = await prisma.missionAssignment.create({
    data: { userId, missionId: picked.id, status: "OFFERED" },
    include: { mission: { include: missionInclude } },
  });

  return { mission: await toMissionDto(assignment.mission, assignment), alreadyActive: false };
}

export async function requestMission(
  userId: string,
  input: { minutes: number; place: PlaceSlug; difficulty: "EASY" | "MEDIUM" | "HARD"; locale?: AppLocale },
) {
  const challenge = pickChallenge(input.place, input.minutes, input.locale ?? "en", input.difficulty);
  const category = await prisma.missionCategory.findUnique({ where: { slug: challenge.category } });
  if (!category) throw new AppError(500, "CATEGORY_MISSING", "Categoria da missão não encontrada.");

  const difficulty = input.difficulty;
  const xpReward = await xpForDifficulty(difficulty, 50);
  const proofType = challenge.proof;
  const flags = proofFlags(proofType);

  const created = await prisma.mission.create({
    data: {
      code: await nextCode(),
      title: challenge.title,
      description: challenge.description,
      categoryId: category.id,
      difficulty,
      estimatedMinutes: challenge.estimatedMinutes,
      xpReward,
      proofType,
      requiresPhoto: flags.requiresPhoto,
      requiresGps: false,
      locationLabel: challenge.place,
      source: "SYSTEM",
      rules: challenge.rules,
    },
    include: missionInclude,
  });

  const assignment = await prisma.missionAssignment.create({
    data: { userId, missionId: created.id, status: "OFFERED" },
    include: { mission: { include: missionInclude } },
  });

  return { mission: await toMissionDto(assignment.mission, assignment), alreadyActive: false };
}

export async function offerCatalogMission(userId: string, missionId: string) {
  const mission = await prisma.mission.findFirst({
    where: { id: missionId, status: "ACTIVE", source: { in: ["MENTOR", "SYSTEM"] } },
    include: missionInclude,
  });
  if (!mission) throw new AppError(404, "MISSION_NOT_FOUND", "Missão não encontrada.");
  const assignment = await prisma.missionAssignment.create({
    data: { userId, missionId: mission.id, status: "OFFERED" },
    include: { mission: { include: missionInclude } },
  });
  return { mission: await toMissionDto(assignment.mission, assignment), alreadyActive: false };
}

async function findOwnedAssignment(userId: string, id: string) {
  const include = { mission: { include: missionInclude } };
  const byAssignment = await prisma.missionAssignment.findFirst({
    where: { id, userId },
    include,
  });
  if (byAssignment) return byAssignment;
  return prisma.missionAssignment.findFirst({
    where: { missionId: id, userId, status: { in: ["OFFERED", "ACCEPTED"] } },
    include,
    orderBy: { offeredAt: "desc" },
  });
}

export async function acceptMission(userId: string, id: string) {
  const assignment = await findOwnedAssignment(userId, id);
  if (!assignment || (assignment.status !== "OFFERED" && assignment.status !== "ACCEPTED")) {
    throw new AppError(404, "MISSION_NOT_FOUND", "Missão não encontrada.");
  }
  if (await expireIfNeeded(assignment)) {
    throw new AppError(409, "MISSION_EXPIRED", "O tempo dessa missão acabou.");
  }
  if (assignment.status === "ACCEPTED") {
    return { mission: await toMissionDto(assignment.mission, assignment) };
  }

  const updated = await prisma.missionAssignment.update({
    where: { id: assignment.id },
    data: {
      status: "ACCEPTED",
      acceptedAt: new Date(),
      expiresAt: new Date(Date.now() + assignment.mission.estimatedMinutes * 60 * 1000),
    },
    include: { mission: { include: missionInclude } },
  });
  audit({ userId, action: "MISSION_ACCEPTED", entity: "MissionAssignment", entityId: updated.id });
  return { mission: await toMissionDto(updated.mission, updated) };
}

export async function completeMission(
  userId: string,
  id: string,
  input: {
    photoUrl?: string;
    videoUrl?: string;
    note?: string;
    latitude?: number;
    longitude?: number;
    confirmed?: boolean;
  },
) {
  const assignment = await findOwnedAssignment(userId, id);
  if (!assignment) throw new AppError(404, "MISSION_NOT_FOUND", "Missão não encontrada.");
  if (assignment.status === "COMPLETED" || assignment.reviewStatus === "PENDING") {
    throw new AppError(409, "MISSION_ALREADY_FINISHED", "Essa missão já foi enviada para validação.");
  }
  if (assignment.status !== "ACCEPTED") {
    throw new AppError(409, "MISSION_NOT_ACCEPTED", "Aceite a missão antes de comprovar.");
  }
  if (await expireIfNeeded(assignment)) {
    throw new AppError(409, "MISSION_EXPIRED", "O tempo dessa missão acabou.");
  }

  const mission = assignment.mission;
  const wantsMedia =
    mission.proofType === "PHOTO" ||
    mission.proofType === "PHOTO_GPS" ||
    mission.proofType === "VIDEO";
  if (wantsMedia && !input.photoUrl && !input.videoUrl) {
    throw new AppError(400, "PROOF_REQUIRED", "Manda uma foto ou um vídeo para fechar a missão.");
  }
  if (mission.proofType === "CONFIRMATION" && !input.confirmed && !input.photoUrl && !input.videoUrl) {
    throw new AppError(400, "PROOF_REQUIRED", "Confirme que você realizou a missão.");
  }
  if (input.photoUrl && !isSafeMedia(input.photoUrl)) {
    throw new AppError(400, "UPLOAD_INVALID", "Não foi possível usar essa imagem.");
  }
  if (input.videoUrl && !isSafeMedia(input.videoUrl)) {
    throw new AppError(400, "UPLOAD_INVALID", "Não foi possível usar esse vídeo.");
  }

  const needsGps = mission.requiresGps || mission.proofType === "GPS" || mission.proofType === "PHOTO_GPS";
  if (needsGps) {
    if (input.latitude == null || input.longitude == null) {
      throw new AppError(400, "LOCATION_REQUIRED", "Ative a localização para comprovar esta missão.");
    }
    if (mission.latitude != null && mission.longitude != null) {
      const radius = mission.radiusMeters ?? (await getNumber("gps_default_radius_meters", 150));
      const distance = distanceMeters(input.latitude, input.longitude, mission.latitude, mission.longitude);
      if (distance > radius) {
        throw new AppError(409, "OUT_OF_RANGE", "Você ainda não está no local da missão.");
      }
    }
  }

  await prisma.missionProof.create({
    data: {
      assignmentId: assignment.id,
      userId,
      type: mission.proofType,
      photoUrl: input.photoUrl,
      videoUrl: input.videoUrl,
      note: input.note,
      latitude: input.latitude,
      longitude: input.longitude,
    },
  });
  await prisma.missionAssignment.update({
    where: { id: assignment.id },
    data: { reviewStatus: "PENDING" },
  });
  audit({
    userId,
    action: "MISSION_SUBMITTED",
    entity: "MissionAssignment",
    entityId: assignment.id,
  });

  return {
    pendingReview: true,
    xpAwarded: 0,
    completion: {
      id: assignment.id,
      missionCode: mission.code,
      missionTitle: mission.title,
      categoryName: mission.category.name,
      difficulty: mission.difficulty,
      xpAwarded: 0,
      completedAt: new Date(),
    },
    unlockedAchievements: [],
    user: await getProfile(userId),
  };
}

export async function markSkipped(userId: string, assignmentId: string, amountCents: number, paymentId: string) {
  const assignment = await prisma.missionAssignment.findFirst({ where: { id: assignmentId, userId } });
  if (!assignment || (assignment.status !== "OFFERED" && assignment.status !== "ACCEPTED")) {
    throw new AppError(409, "MISSION_ALREADY_FINISHED", "Essa missão não pode mais ser pulada.");
  }

  await prisma.$transaction([
    prisma.missionAssignment.update({
      where: { id: assignment.id },
      data: { status: "SKIPPED", skippedAt: new Date() },
    }),
    prisma.skipTransaction.create({
      data: { userId, assignmentId: assignment.id, paymentId, amountCents },
    }),
  ]);
  audit({
    userId,
    action: "MISSION_SKIPPED",
    entity: "MissionAssignment",
    entityId: assignment.id,
    metadata: { amountCents, paymentId },
  });
  return null;
}

async function nextCode() {
  const rows = await prisma.mission.findMany({ select: { code: true } });
  const max = rows.reduce((highest, row) => {
    const value = Number(row.code);
    return Number.isFinite(value) ? Math.max(highest, value) : highest;
  }, 0);
  return String(max + 1).padStart(3, "0");
}

export async function createUserMission(
  userId: string,
  input: {
    title: string;
    description: string;
    categorySlug: string;
    difficulty: Difficulty;
    estimatedMinutes: number;
    proofType: ProofType;
    xpReward?: number;
    latitude?: number;
    longitude?: number;
    radiusMeters?: number;
    locationLabel?: string;
    rules?: string;
  },
  mentor: boolean,
) {
  const activeMentor = await getActiveMentor(userId);
  if (!activeMentor) {
    throw new AppError(403, "MENTOR_REQUIRED", "Só um mentor cria desafios.");
  }
  if (!mentor && input.difficulty === "MENTOR") {
    throw new AppError(403, "MENTOR_REQUIRED", "A dificuldade Mentor é exclusiva de mentores.");
  }
  if ((input.latitude == null) !== (input.longitude == null)) {
    throw new AppError(400, "VALIDATION_ERROR", "Informe latitude e longitude juntas.");
  }

  const review = reviewMissionText([input.title, input.description, input.rules ?? ""]);
  if (!review.ok) {
    audit({ userId, action: "MISSION_REJECTED", entity: "Mission", metadata: { reason: review.reason } });
    throw new AppError(400, "MISSION_REJECTED", "Essa missão não passou na revisão de segurança.");
  }

  const category = await prisma.missionCategory.findUnique({ where: { slug: input.categorySlug } });
  if (!category?.active) throw new AppError(400, "VALIDATION_ERROR", "Escolha uma categoria válida.");

  const min = await getNumber("xp_user_mission_min", 20);
  const max = await getNumber(mentor ? "xp_mentor_mission_max" : "xp_user_mission_max", mentor ? 500 : 250);
  const xp = input.xpReward ?? (await xpForDifficulty(input.difficulty, min));
  if (xp < min || xp > max) {
    throw new AppError(400, "VALIDATION_ERROR", `O XP precisa ficar entre ${min} e ${max}.`);
  }

  const flags = proofFlags(input.proofType);
  const auto = await getBoolean("auto_approve_missions", true);
  const mission = await prisma.mission.create({
    data: {
      code: await nextCode(),
      title: input.title.trim(),
      description: input.description.trim(),
      categoryId: category.id,
      difficulty: input.difficulty,
      estimatedMinutes: input.estimatedMinutes,
      xpReward: xp,
      proofType: input.proofType,
      requiresPhoto: flags.requiresPhoto,
      requiresGps: flags.requiresGps || input.latitude != null,
      latitude: input.latitude,
      longitude: input.longitude,
      radiusMeters:
        input.latitude != null ? (input.radiusMeters ?? (await getNumber("gps_default_radius_meters", 150))) : null,
      locationLabel: input.locationLabel?.trim(),
      source: mentor ? "MENTOR" : "USER",
      status: auto ? "ACTIVE" : "PENDING_REVIEW",
      createdById: userId,
      isMentorChallenge: mentor,
      rules: input.rules?.trim(),
    },
    include: missionInclude,
  });

  await prisma.userCreatedMission.create({
    data: {
      missionId: mission.id,
      userId,
      moderationStatus: auto ? "approved" : "pending",
    },
  });
  await prisma.user.update({
    where: { id: userId },
    data: { createdMissionsCount: { increment: 1 } },
  });
  const unlocked = await awardAchievements(userId);
  audit({ userId, action: "MISSION_CREATED", entity: "Mission", entityId: mission.id });

  return {
    mission: await toMissionDto(mission),
    pendingReview: !auto,
    unlockedAchievements: unlocked,
  };
}

export async function listCreated(userId: string) {
  const missions = await prisma.mission.findMany({
    where: { createdById: userId },
    include: missionInclude,
    orderBy: { createdAt: "desc" },
  });
  return Promise.all(missions.map((mission) => toMissionDto(mission)));
}

const DIFFICULTY_RANK: Record<string, number> = { MENTOR: 0, HARD: 1, MEDIUM: 2, EASY: 3 };

export async function listExplore(query: {
  category?: string;
  source?: "SYSTEM" | "USER" | "MENTOR";
  sort?: "hard" | "popular" | "rated";
  page: number;
  limit: number;
}) {
  const category = query.category
    ? await prisma.missionCategory.findUnique({ where: { slug: query.category } })
    : null;
  const where: Prisma.MissionWhereInput = {
    status: "ACTIVE",
    source: query.source,
    categoryId: category?.id,
  };
  const rows = await prisma.mission.findMany({
    where,
    include: {
      ...missionInclude,
      _count: { select: { completions: true } },
      completions: { select: { rating: true } },
    },
    take: 80,
  });

  const mapped = await Promise.all(
    rows.map((mission) => {
      const ratings = mission.completions.map((item) => item.rating).filter((item): item is number => item != null);
      const averageRating = ratings.length ? ratings.reduce((sum, item) => sum + item, 0) / ratings.length : null;
      const { completions: _completions, _count, ...rest } = mission;
      return toMissionDto(rest, null, {
        completionsCount: _count.completions,
        averageRating,
        ratingCount: ratings.length,
      }).then((dto) => ({
        dto,
        difficultyRank: DIFFICULTY_RANK[mission.difficulty] ?? 9,
        completionsCount: _count.completions,
        averageRating: averageRating ?? 0,
      }));
    }),
  );

  mapped.sort((a, b) => {
    if (query.sort === "popular") return b.completionsCount - a.completionsCount;
    if (query.sort === "rated") return b.averageRating - a.averageRating || b.completionsCount - a.completionsCount;
    return a.difficultyRank - b.difficultyRank || b.completionsCount - a.completionsCount;
  });

  const start = (query.page - 1) * query.limit;
  return {
    page: query.page,
    limit: query.limit,
    total: mapped.length,
    items: mapped.slice(start, start + query.limit).map((item) => item.dto),
  };
}

export async function rateCompletion(userId: string, completionId: string, rating: number) {
  const completion = await prisma.missionCompletion.findFirst({ where: { id: completionId, userId } });
  if (!completion) throw new AppError(404, "MISSION_NOT_FOUND", "Conclusão não encontrada.");
  if (completion.rating != null) throw new AppError(409, "ALREADY_RATED", "Essa missão já foi avaliada.");
  await prisma.missionCompletion.update({ where: { id: completionId }, data: { rating } });
  return { ok: true, rating };
}

export async function getMission(userId: string, id: string) {
  const assignment = await findOwnedAssignment(userId, id);
  if (assignment) {
    if (await expireIfNeeded(assignment)) {
      throw new AppError(409, "MISSION_EXPIRED", "O tempo dessa missão acabou.");
    }
    return { mission: await toMissionDto(assignment.mission, assignment) };
  }
  const mission = await prisma.mission.findUnique({ where: { id }, include: missionInclude });
  if (!mission) throw new AppError(404, "MISSION_NOT_FOUND", "Missão não encontrada.");
  return { mission: await toMissionDto(mission) };
}

export async function listHistory(userId: string, page: number, limit: number) {
  const where = { userId };
  const [items, total] = await Promise.all([
    prisma.missionCompletion.findMany({
      where,
      include: { mission: { select: { source: true, proofType: true, category: { select: { slug: true } } } } },
      orderBy: { completedAt: "desc" },
      skip: (page - 1) * limit,
      take: limit,
    }),
    prisma.missionCompletion.count({ where }),
  ]);
  return {
    page,
    limit,
    total,
    items: items.map((item) => ({
      id: item.id,
      missionId: item.missionId,
      missionCode: item.missionCode,
      label: `MISSÃO #${item.missionCode}`,
      missionTitle: item.missionTitle,
      categoryName: item.categoryName,
      categorySlug: item.mission.category.slug,
      difficulty: item.difficulty,
      xpAwarded: item.xpAwarded,
      source: item.mission.source,
      proofType: item.mission.proofType,
      completedAt: item.completedAt,
    })),
  };
}

export async function listMentorChallenges() {
  const missions = await prisma.mission.findMany({
    where: { status: "ACTIVE", source: "MENTOR" },
    include: missionInclude,
    orderBy: { createdAt: "desc" },
    take: 50,
  });
  return Promise.all(missions.map((mission) => toMissionDto(mission)));
}

export async function moderateMission(id: string, status: "ACTIVE" | "REJECTED", reason?: string) {
  const mission = await prisma.mission.findUnique({ where: { id } });
  if (!mission) throw new AppError(404, "MISSION_NOT_FOUND", "Missão não encontrada.");
  const updated = await prisma.mission.update({
    where: { id },
    data: { status, rejectionReason: reason },
    include: missionInclude,
  });
  await prisma.userCreatedMission.updateMany({
    where: { missionId: id },
    data: {
      moderationStatus: status === "ACTIVE" ? "approved" : "rejected",
      rejectionReason: reason,
      reviewedAt: new Date(),
    },
  });
  return { mission: await toMissionDto(updated) };
}

function startOfToday() {
  const now = new Date();
  return new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate()));
}

async function reviewsDoneToday(userId: string) {
  return prisma.missionReview.count({
    where: { reviewerId: userId, createdAt: { gte: startOfToday() } },
  });
}

export async function listPendingReviews(userId: string) {
  const rows = await prisma.missionAssignment.findMany({
    where: { reviewStatus: "PENDING", userId: { not: userId } },
    include: {
      user: { select: { name: true, username: true } },
      mission: { include: missionInclude },
      proof: true,
    },
    orderBy: { offeredAt: "asc" },
    take: 30,
  });
  return {
    doneToday: await reviewsDoneToday(userId),
    items: rows.map((row) => ({
      assignmentId: row.id,
      playerName: row.user.name,
      username: row.user.username,
      title: row.mission.title,
      description: row.mission.description,
      proofType: row.proof?.type ?? row.mission.proofType,
      photoUrl: row.proof?.photoUrl ?? null,
      videoUrl: row.proof?.videoUrl ?? null,
      note: row.proof?.note ?? null,
    })),
  };
}

export async function reviewSubmission(userId: string, assignmentId: string, decision: "APPROVED" | "REJECTED") {
  const assignment = await prisma.missionAssignment.findUnique({
    where: { id: assignmentId },
    include: { mission: { include: missionInclude }, proof: true },
  });
  if (!assignment || assignment.reviewStatus !== "PENDING") {
    throw new AppError(409, "ALREADY_REVIEWED", "Essa prova já saiu da fila.");
  }
  if (assignment.userId === userId) {
    throw new AppError(403, "SELF_REVIEW", "Você não valida a própria missão.");
  }

  if (decision === "REJECTED") {
    const stillOpen = assignment.expiresAt != null && assignment.expiresAt.getTime() > Date.now();
    const expiresAt = stillOpen
      ? assignment.expiresAt
      : new Date(Date.now() + assignment.mission.estimatedMinutes * 60 * 1000);
    const claimed = await prisma.$transaction(async (tx) => {
      const updated = await tx.missionAssignment.updateMany({
        where: { id: assignmentId, reviewStatus: "PENDING", userId: { not: userId } },
        data: { reviewStatus: "REJECTED", expiresAt },
      });
      if (updated.count !== 1) return false;
      await tx.missionReview.create({
        data: { assignmentId, reviewerId: userId, decision },
      });
      await tx.missionProof.deleteMany({ where: { assignmentId } });
      return true;
    });
    if (!claimed) throw new AppError(409, "ALREADY_REVIEWED", "Essa prova já saiu da fila.");
    await notifyUser({
      userId: assignment.userId,
      type: "MISSION",
      title: "Prova recusada",
      body: `A comunidade não validou "${assignment.mission.title}". Envie outra prova antes do tempo acabar.`,
    });
    return { doneToday: await reviewsDoneToday(userId), decision };
  }

  const mission = assignment.mission;
  const xpAwarded = mission.source === "SYSTEM" ? await xpForDifficulty(mission.difficulty, mission.xpReward) : mission.xpReward;
  const { base, step } = await getLevelConfig();
  const claimed = await prisma.$transaction(async (tx) => {
    const updated = await tx.missionAssignment.updateMany({
      where: { id: assignmentId, reviewStatus: "PENDING", userId: { not: userId } },
      data: { status: "COMPLETED", reviewStatus: "APPROVED", completedAt: new Date(), xpAwarded },
    });
    if (updated.count !== 1) return false;
    await tx.missionReview.create({
      data: { assignmentId, reviewerId: userId, decision },
    });
    await tx.missionCompletion.create({
      data: {
        userId: assignment.userId,
        missionId: mission.id,
        assignmentId: assignment.id,
        xpAwarded,
        categoryName: mission.category.name,
        difficulty: mission.difficulty,
        missionCode: mission.code,
        missionTitle: mission.title,
      },
    });
    const player = await tx.user.findUniqueOrThrow({ where: { id: assignment.userId } });
    const progress = progressFromTotalXp(player.xp + xpAwarded, base, step);
    await tx.user.update({
      where: { id: assignment.userId },
      data: { xp: player.xp + xpAwarded, level: progress.level, completedMissionsCount: { increment: 1 } },
    });
    return true;
  });
  if (!claimed) throw new AppError(409, "ALREADY_REVIEWED", "Essa prova já saiu da fila.");
  await awardAchievements(assignment.userId);
  await notifyUser({
    userId: assignment.userId,
    type: "MISSION",
    title: "Missão validada",
    body: `"${mission.title}" valeu +${xpAwarded} XP.`,
  });
  return { doneToday: await reviewsDoneToday(userId), decision, xpAwarded };
}
