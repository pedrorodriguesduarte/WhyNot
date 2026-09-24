import type { Difficulty, Mentor, User } from "@prisma/client";
import { getLevelConfig } from "../../lib/config";
import { AppError } from "../../lib/errors";
import { prisma } from "../../lib/prisma";
import { progressFromTotalXp } from "../../lib/xp";
import { getActiveMentor } from "../mentor/mentor.service";

function dateOnly(value: Date) {
  return value.toISOString().slice(0, 10);
}

export async function presentUser(user: User, mentor?: Mentor | null) {
  const active = mentor === undefined ? await getActiveMentor(user.id) : mentor;
  const { base, step } = await getLevelConfig();
  const progress = progressFromTotalXp(user.xp, base, step);

  if (progress.level !== user.level) {
    await prisma.user.update({ where: { id: user.id }, data: { level: progress.level } });
  }

  return {
    id: user.id,
    name: user.name,
    username: user.username,
    email: user.email,
    birthDate: dateOnly(user.birthDate),
    avatarUrl: user.avatarUrl,
    xp: user.xp,
    level: progress.level,
    xpIntoLevel: progress.xpIntoLevel,
    xpForNextLevel: progress.xpForNextLevel,
    completedMissionsCount: user.completedMissionsCount,
    createdMissionsCount: user.createdMissionsCount,
    onboardingCompleted: user.onboardingCompleted,
    mentor: active
      ? { active: true, type: active.type, endsAt: active.endsAt }
      : { active: false, type: null, endsAt: null },
  };
}

export async function listExploreUsers(currentUserId: string) {
  const users = await prisma.user.findMany({
    where: { onboardingCompleted: true, id: { not: currentUserId } },
    orderBy: [{ level: "desc" }, { xp: "desc" }],
    take: 24,
    select: {
      id: true,
      name: true,
      username: true,
      avatarUrl: true,
      xp: true,
      level: true,
      completedMissionsCount: true,
    },
  });
  return users;
}

export async function getProfile(userId: string) {
  const user = await prisma.user.findUnique({ where: { id: userId } });
  if (!user) throw new AppError(404, "USER_NOT_FOUND", "Usuário não encontrado.");
  return presentUser(user);
}

export async function updateProfile(
  userId: string,
  input: { name?: string; avatarUrl?: string | null; fcmToken?: string | null },
) {
  const user = await prisma.user.update({
    where: { id: userId },
    data: {
      name: input.name?.trim(),
      avatarUrl: input.avatarUrl,
      fcmToken: input.fcmToken,
    },
  });
  return presentUser(user);
}

export async function getPreferences(userId: string) {
  const preference = await prisma.userPreference.findUnique({
    where: { userId },
    include: { categories: { include: { category: true } } },
  });
  if (!preference) throw new AppError(404, "PREFERENCES_NOT_FOUND", "Preferências não encontradas.");

  return {
    availableMinutes: preference.availableMinutes,
    maxDistanceKm: preference.maxDistanceKm,
    locationEnabled: preference.locationEnabled,
    difficulty: preference.difficulty,
    categories: preference.categories
      .map((item) => item.category)
      .sort((a, b) => a.sortOrder - b.sortOrder)
      .map((category) => ({
        id: category.id,
        slug: category.slug,
        name: category.name,
        description: category.description,
        icon: category.icon,
      })),
  };
}

export async function updatePreferences(
  userId: string,
  input: {
    categorySlugs: string[];
    availableMinutes: number;
    maxDistanceKm?: number;
    locationEnabled: boolean;
    difficulty?: Difficulty | null;
    completeOnboarding?: boolean;
  },
) {
  const categories = await prisma.missionCategory.findMany({
    where: { slug: { in: input.categorySlugs }, active: true },
  });
  if (categories.length !== new Set(input.categorySlugs).size) {
    throw new AppError(400, "VALIDATION_ERROR", "Escolha categorias válidas.");
  }

  const preference = await prisma.userPreference.upsert({
    where: { userId },
    update: {
      availableMinutes: input.availableMinutes,
      maxDistanceKm: input.maxDistanceKm,
      locationEnabled: input.locationEnabled,
      difficulty: input.difficulty ?? null,
    },
    create: {
      userId,
      availableMinutes: input.availableMinutes,
      maxDistanceKm: input.maxDistanceKm ?? 5,
      locationEnabled: input.locationEnabled,
      difficulty: input.difficulty ?? null,
    },
  });

  await prisma.userPreferenceCategory.deleteMany({ where: { preferenceId: preference.id } });
  await prisma.userPreferenceCategory.createMany({
    data: categories.map((category) => ({ preferenceId: preference.id, categoryId: category.id })),
  });

  if (input.completeOnboarding) {
    await prisma.user.update({ where: { id: userId }, data: { onboardingCompleted: true } });
  }

  return getPreferences(userId);
}
