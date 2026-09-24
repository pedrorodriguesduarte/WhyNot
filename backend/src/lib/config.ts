import { CONFIG_DEFAULTS } from "../config/defaults";
import { prisma } from "./prisma";

let cache: Map<string, string> | null = null;
let loadedAt = 0;

export function clearConfigCache() {
  cache = null;
}

export async function ensureConfig() {
  for (const item of CONFIG_DEFAULTS) {
    await prisma.appConfig.upsert({
      where: { key: item.key },
      update: {},
      create: item,
    });
  }
  clearConfigCache();
}

export async function getConfigMap() {
  if (cache && Date.now() - loadedAt < 5000) return cache;
  const rows = await prisma.appConfig.findMany();
  cache = new Map(rows.map((row) => [row.key, row.value]));
  loadedAt = Date.now();
  return cache;
}

export async function getNumber(key: string, fallback: number) {
  const map = await getConfigMap();
  const parsed = Number(map.get(key));
  return Number.isFinite(parsed) ? parsed : fallback;
}

export async function getBoolean(key: string, fallback: boolean) {
  const map = await getConfigMap();
  const value = map.get(key);
  if (value === undefined) return fallback;
  return value === "true" || value === "1";
}

export async function getLevelConfig() {
  const base = await getNumber("level_xp_base", 400);
  const step = await getNumber("level_xp_step", 100);
  return { base, step };
}

export async function xpForDifficulty(difficulty: string, fallback: number) {
  return getNumber(`xp_${difficulty.toLowerCase()}`, fallback);
}
