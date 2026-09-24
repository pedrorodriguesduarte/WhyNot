import { audit } from "../../lib/audit";
import { getNumber } from "../../lib/config";
import { notifyUser } from "../../lib/notify";
import { prisma } from "../../lib/prisma";
import { awardAchievements } from "../achievements/achievements.service";

export async function getActiveMentor(userId: string) {
  await prisma.mentor.updateMany({
    where: { userId, status: "ACTIVE", endsAt: { lte: new Date() } },
    data: { status: "EXPIRED" },
  });

  return prisma.mentor.findFirst({
    where: {
      userId,
      status: "ACTIVE",
      OR: [{ endsAt: null }, { endsAt: { gt: new Date() } }],
    },
    orderBy: { createdAt: "desc" },
  });
}

function presentMentor(mentor: { type: "LOTTERY" | "PREMIUM"; status: string; startsAt: Date; endsAt: Date | null }) {
  return {
    active: mentor.status === "ACTIVE",
    type: mentor.type,
    startsAt: mentor.startsAt,
    endsAt: mentor.endsAt,
  };
}

export async function listActiveMentors() {
  const now = new Date();
  const rows = await prisma.mentor.findMany({
    where: {
      status: "ACTIVE",
      OR: [{ endsAt: null }, { endsAt: { gt: now } }],
    },
    include: {
      user: { select: { id: true, name: true, username: true, avatarUrl: true, level: true, xp: true, completedMissionsCount: true } },
    },
    orderBy: { createdAt: "desc" },
  });
  const seen = new Set<string>();
  const items = [];
  for (const row of rows) {
    if (seen.has(row.userId)) continue;
    seen.add(row.userId);
    items.push({
      id: row.user.id,
      name: row.user.name,
      username: row.user.username,
      avatarUrl: row.user.avatarUrl,
      level: row.user.level,
      xp: row.user.xp,
      completedMissionsCount: row.user.completedMissionsCount,
    });
  }
  return { items };
}

export async function mentorStatus(userId: string) {
  const mentor = await getActiveMentor(userId);
  const created = await prisma.mission.findMany({
    where: { createdById: userId },
    select: { id: true },
  });
  const communityCompletions = created.length
    ? await prisma.missionCompletion.count({ where: { missionId: { in: created.map((item) => item.id) } } })
    : 0;
  const today = new Date();
  const start = new Date(Date.UTC(today.getUTCFullYear(), today.getUTCMonth(), today.getUTCDate()));
  const reviewsToday = await prisma.missionReview.count({
    where: { reviewerId: userId, createdAt: { gte: start } },
  });

  return {
    active: Boolean(mentor),
    type: mentor?.type ?? null,
    startsAt: mentor?.startsAt ?? null,
    endsAt: mentor?.endsAt ?? null,
    createdMissions: created.length,
    communityCompletions,
    reviewsToday,
    reviewsGoal: 5,
    premiumPriceCents: await getNumber("mentor_premium_price_cents", 3990),
    lotteryPercent: await getNumber("mentor_lottery_percent", 10),
  };
}

export async function activatePremium(userId: string, paymentId: string) {
  const now = new Date();
  const until = new Date(now.getTime() + 30 * 24 * 60 * 60 * 1000);
  const current = await getActiveMentor(userId);
  const mentor = current
    ? await prisma.mentor.update({
        where: { id: current.id },
        data: {
          type: "PREMIUM",
          endsAt: current.endsAt && current.endsAt > until ? current.endsAt : until,
          paymentId: current.paymentId ?? paymentId,
        },
      })
    : await prisma.mentor.create({
        data: {
          userId,
          type: "PREMIUM",
          status: "ACTIVE",
          startsAt: now,
          endsAt: until,
          paymentId,
        },
      });

  const unlocked = await awardAchievements(userId);
  await notifyUser({
    userId,
    type: "MENTOR",
    title: "Você é Mentor WHY NOT",
    body: "Seu Mentor Premium está ativo. Crie desafios para a comunidade.",
  });
  audit({ userId, action: "MENTOR_PREMIUM", entity: "Mentor", entityId: mentor.id, metadata: { paymentId } });
  return { mentor: presentMentor(mentor), unlockedAchievements: unlocked };
}

function shuffle(ids: string[]) {
  const copy = [...ids];
  for (let index = copy.length - 1; index > 0; index -= 1) {
    const swap = Math.floor(Math.random() * (index + 1));
    [copy[index], copy[swap]] = [copy[swap], copy[index]];
  }
  return copy;
}

function endOfUtcMonth(date: Date) {
  return new Date(Date.UTC(date.getUTCFullYear(), date.getUTCMonth() + 1, 1) - 1000);
}

export async function runLottery() {
  const now = new Date();
  const period = `${now.getUTCFullYear()}-${String(now.getUTCMonth() + 1).padStart(2, "0")}`;
  const existing = await prisma.mentorSelection.findUnique({ where: { period } });
  if (existing) {
    return {
      alreadyRan: true,
      period,
      eligibleCount: existing.eligibleCount,
      selectedCount: existing.selectedCount,
    };
  }

  const percent = await getNumber("mentor_lottery_percent", 10);
  const days = await getNumber("active_user_days", 30);
  const since = new Date(Date.now() - days * 24 * 60 * 60 * 1000);
  const activeMentors = await prisma.mentor.findMany({
    where: { status: "ACTIVE", OR: [{ endsAt: null }, { endsAt: { gt: now } }] },
    select: { userId: true },
  });
  const mentorIds = new Set(activeMentors.map((item) => item.userId));
  const users = await prisma.user.findMany({
    where: {
      onboardingCompleted: true,
      OR: [
        { createdAt: { gte: since } },
        { updatedAt: { gte: since } },
        { completions: { some: { completedAt: { gte: since } } } },
      ],
    },
    select: { id: true },
  });
  const eligible = users.map((user) => user.id).filter((id) => !mentorIds.has(id));
  const selected = shuffle(eligible).slice(0, Math.round((eligible.length * percent) / 100));
  const endsAt = endOfUtcMonth(now);

  await prisma.$transaction(async (tx) => {
    const selection = await tx.mentorSelection.create({
      data: {
        period,
        percentage: percent,
        eligibleCount: eligible.length,
        selectedCount: selected.length,
      },
    });
    if (!selected.length) return;
    await tx.mentorSelectionEntry.createMany({
      data: selected.map((userId) => ({ selectionId: selection.id, userId })),
    });
    await tx.mentor.createMany({
      data: selected.map((userId) => ({
        userId,
        type: "LOTTERY" as const,
        status: "ACTIVE" as const,
        startsAt: now,
        endsAt,
      })),
    });
  });

  for (const userId of selected) {
    await notifyUser({
      userId,
      type: "MENTOR",
      title: "Você foi escolhido!",
      body: "Você é um Mentor WHY NOT neste mês. Agora você pode criar desafios especiais para a comunidade.",
    });
    await awardAchievements(userId);
  }

  audit({
    action: "MENTOR_LOTTERY",
    entity: "MentorSelection",
    entityId: period,
    metadata: { eligible: eligible.length, selected: selected.length },
  });

  return { alreadyRan: false, period, eligibleCount: eligible.length, selectedCount: selected.length };
}
