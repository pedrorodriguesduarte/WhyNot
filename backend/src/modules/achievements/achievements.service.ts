import type { Achievement, Prisma } from "@prisma/client";
import { ACHIEVEMENT_CATALOG } from "./catalog";
import { getLevelConfig } from "../../lib/config";
import { notifyUser } from "../../lib/notify";
import { prisma } from "../../lib/prisma";
import { progressFromTotalXp } from "../../lib/xp";

type Tx = Prisma.TransactionClient;

function dayKey(date: Date) {
  return date.toISOString().slice(0, 10);
}

function shiftDay(date: Date, days: number) {
  const next = new Date(date);
  next.setUTCDate(next.getUTCDate() + days);
  return next;
}

export function currentStreak(dates: Date[], now = new Date()) {
  const days = new Set(dates.map(dayKey));
  let cursor = new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate()));
  if (!days.has(dayKey(cursor))) {
    cursor = shiftDay(cursor, -1);
    if (!days.has(dayKey(cursor))) return 0;
  }
  let count = 0;
  while (days.has(dayKey(cursor))) {
    count += 1;
    cursor = shiftDay(cursor, -1);
  }
  return count;
}

export async function ensureAchievementCatalog() {
  for (const entry of ACHIEVEMENT_CATALOG) {
    await prisma.achievement.upsert({
      where: { slug: entry.slug },
      update: {
        name: entry.name,
        description: entry.description,
        icon: entry.icon,
        criteriaType: entry.criteriaType,
        criteriaValue: entry.criteriaValue,
        categorySlug: entry.categorySlug,
        xpBonus: entry.xpBonus,
        active: true,
      },
      create: entry,
    });
  }
}

export function presentAchievement(
  achievement: Achievement,
  unlockedAt?: Date | null,
  legends: Array<{ name: string; username: string }> = [],
) {
  return {
    id: achievement.id,
    slug: achievement.slug,
    name: achievement.name,
    description: achievement.description,
    icon: achievement.icon,
    criteriaType: achievement.criteriaType,
    criteriaValue: achievement.criteriaValue,
    xpBonus: achievement.xpBonus,
    unlocked: Boolean(unlockedAt),
    unlockedAt: unlockedAt ?? null,
    exclusive: achievement.criteriaType === "STREAK_PIONEER",
    legends,
  };
}

export async function evaluateAchievements(tx: Tx, userId: string) {
  const [achievements, already, user, completions, mentor] = await Promise.all([
    tx.achievement.findMany({ where: { active: true } }),
    tx.userAchievement.findMany({ where: { userId } }),
    tx.user.findUniqueOrThrow({ where: { id: userId } }),
    tx.missionCompletion.findMany({
      where: { userId },
      include: { mission: { include: { category: true } } },
    }),
    tx.mentor.findFirst({
      where: {
        userId,
        status: "ACTIVE",
        OR: [{ endsAt: null }, { endsAt: { gt: new Date() } }],
      },
    }),
  ]);

  const owned = new Set(already.map((item) => item.achievementId));
  const unlocked: Achievement[] = [];
  const streak = currentStreak(completions.map((item) => item.completedAt));

  for (const achievement of achievements) {
    if (owned.has(achievement.id)) continue;
    let met = false;
    if (achievement.criteriaType === "MISSIONS_COMPLETED") met = completions.length >= achievement.criteriaValue;
    if (achievement.criteriaType === "MISSIONS_CREATED") met = user.createdMissionsCount >= achievement.criteriaValue;
    if (achievement.criteriaType === "CATEGORY_COMPLETED") {
      met =
        completions.filter((item) => item.mission.category.slug === achievement.categorySlug).length >=
        achievement.criteriaValue;
    }
    if (achievement.criteriaType === "HARD_COMPLETED") {
      met =
        completions.filter((item) => item.difficulty === "HARD" || item.difficulty === "MENTOR").length >=
        achievement.criteriaValue;
    }
    if (achievement.criteriaType === "IS_MENTOR") met = Boolean(mentor);
    if (achievement.criteriaType === "XP_REACHED") met = user.xp >= achievement.criteriaValue;
    if (achievement.criteriaType === "STREAK_DAYS") met = streak >= achievement.criteriaValue;
    if (achievement.criteriaType === "STREAK_PIONEER" && streak >= achievement.criteriaValue) {
      const taken = await tx.userAchievement.count({ where: { achievementId: achievement.id } });
      met = taken < 5;
    }
    if (!met) continue;
    await tx.userAchievement.create({ data: { userId, achievementId: achievement.id } });
    unlocked.push(achievement);
  }

  return unlocked;
}

export async function applyAchievementBonus(tx: Tx, userId: string, unlocked: Achievement[]) {
  const bonus = unlocked.reduce((sum, item) => sum + item.xpBonus, 0);
  if (bonus <= 0) return;
  const user = await tx.user.findUniqueOrThrow({ where: { id: userId } });
  const { base, step } = await getLevelConfig();
  const progress = progressFromTotalXp(user.xp + bonus, base, step);
  await tx.user.update({
    where: { id: userId },
    data: { xp: user.xp + bonus, level: progress.level },
  });
}

export async function announceAchievements(userId: string, unlocked: Achievement[]) {
  for (const achievement of unlocked) {
    await notifyUser({
      userId,
      type: "ACHIEVEMENT",
      title: "Você desbloqueou uma conquista",
      body: achievement.name,
      data: { slug: achievement.slug },
    });
  }
}

export async function awardAchievements(userId: string) {
  const unlocked = await prisma.$transaction(async (tx) => {
    const list = await evaluateAchievements(tx, userId);
    await applyAchievementBonus(tx, userId, list);
    return list;
  });
  await announceAchievements(userId, unlocked);
  return unlocked.map((item) => presentAchievement(item, new Date()));
}

export async function listAchievements(userId: string) {
  await ensureAchievementCatalog();
  const [achievements, unlocked] = await Promise.all([
    prisma.achievement.findMany({ where: { active: true }, orderBy: [{ criteriaValue: "asc" }, { slug: "asc" }] }),
    prisma.userAchievement.findMany({ where: { userId } }),
  ]);
  const pioneer = achievements.find((item) => item.criteriaType === "STREAK_PIONEER");
  const legends = pioneer
    ? await prisma.userAchievement.findMany({
        where: { achievementId: pioneer.id },
        orderBy: { unlockedAt: "asc" },
        take: 5,
        include: { user: { select: { name: true, username: true } } },
      })
    : [];
  const names = legends.map((row) => ({ name: row.user.name, username: row.user.username }));
  const byId = new Map(unlocked.map((item) => [item.achievementId, item.unlockedAt]));
  return achievements.map((item) =>
    presentAchievement(item, byId.get(item.id) ?? null, item.id === pioneer?.id ? names : []),
  );
}
