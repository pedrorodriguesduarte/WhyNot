export function xpRequiredForLevel(level: number, base: number, step: number) {
  return base + (level - 1) * step;
}

export function progressFromTotalXp(totalXp: number, base: number, step: number) {
  let level = 1;
  let remaining = Math.max(0, totalXp);

  while (remaining >= xpRequiredForLevel(level, base, step) && level < 500) {
    remaining -= xpRequiredForLevel(level, base, step);
    level += 1;
  }

  return {
    level,
    xpIntoLevel: remaining,
    xpForNextLevel: xpRequiredForLevel(level, base, step),
  };
}
