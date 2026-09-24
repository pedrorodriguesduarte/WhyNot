export type AchievementSeed = {
  slug: string;
  name: string;
  description: string;
  icon: string;
  criteriaType: string;
  criteriaValue: number;
  categorySlug: string | null;
  xpBonus: number;
};

function item(
  slug: string,
  name: string,
  description: string,
  icon: string,
  criteriaType: string,
  criteriaValue: number,
  xpBonus: number,
  categorySlug: string | null = null,
): AchievementSeed {
  return { slug, name, description, icon, criteriaType, criteriaValue, categorySlug, xpBonus };
}

const missionMarks = [20, 30, 40, 75, 100, 150, 200, 250, 300, 400, 500, 750, 1000];
const streakMarks = [10, 20, 30, 40, 50, 60, 75, 100, 150, 200, 250, 300, 365, 400, 500];
const hardMarks = [10, 25, 50, 100];
const xpMarks = [1000, 5000, 10000, 25000, 50000, 100000];
const categories: Array<[string, string]> = [
  ["exploracao", "exploração"],
  ["fitness", "movimento"],
  ["social", "social"],
  ["criatividade", "criação"],
  ["comida", "comida"],
  ["cidade", "cidade"],
  ["coragem", "coragem"],
  ["fotografia", "foto"],
  ["natureza", "natureza"],
];

export const ACHIEVEMENT_CATALOG: AchievementSeed[] = [
  item("primeira-missao", "Primeira Missão", "Conclua a sua primeira missão.", "flag", "MISSIONS_COMPLETED", 1, 20),
  item("dez-missoes", "10 Missões", "Conclua 10 missões.", "medal", "MISSIONS_COMPLETED", 10, 50),
  item("cinquenta-missoes", "50 Missões", "Conclua 50 missões.", "medal", "MISSIONS_COMPLETED", 50, 120),
  ...missionMarks.map((count) =>
    item(
      `missoes-${count}`,
      `${count} missões`,
      `Conclua ${count} missões. Cada uma conta. Nenhuma some.`,
      count >= 500 ? "crown" : count >= 100 ? "flame" : "medal",
      "MISSIONS_COMPLETED",
      count,
      Math.min(2000, 40 + count),
    ),
  ),
  ...streakMarks.map((days) =>
    item(
      `streak-${days}`,
      `${days} dias seguidos`,
      days === 500
        ? "Faça pelo menos uma missão por 500 dias seguidos. As 5 primeiras pessoas entram no mural e ganham o ícone exclusivo."
        : `Faça pelo menos uma missão por ${days} dias seguidos, sem furar a sequência.`,
      days >= 365 ? "crown" : "calendar",
      "STREAK_DAYS",
      days,
      days >= 365 ? 1500 : 20 + days * 2,
    ),
  ),
  item(
    "pioneiros-500",
    "Ícone dos 500",
    "Exclusivo das 5 primeiras pessoas a fechar 500 dias seguidos. O nome fica no mural da plataforma.",
    "crown",
    "STREAK_PIONEER",
    500,
    5000,
  ),
  item("explorador", "Explorador", "Conclua 3 missões de exploração.", "compass", "CATEGORY_COMPLETED", 3, 30, "exploracao"),
  item("desafiador", "Desafiador", "Conclua 3 missões difíceis.", "flame", "HARD_COMPLETED", 3, 40),
  ...hardMarks.map((count) =>
    item(
      `dificeis-${count}`,
      `${count} difíceis`,
      `Conclua ${count} missões difíceis ou de mentor.`,
      "flame",
      "HARD_COMPLETED",
      count,
      80 + count * 4,
    ),
  ),
  item("mentor", "Mentor", "Torne-se um Mentor WHY NOT.", "badge", "IS_MENTOR", 1, 50),
  item("primeira-criada", "Primeira Missão Criada", "Crie uma missão para a comunidade.", "plus", "MISSIONS_CREATED", 1, 25),
  item("cinco-criadas", "5 criadas", "Crie 5 missões que a comunidade possa jogar.", "plus", "MISSIONS_CREATED", 5, 80),
  item("vinte-criadas", "20 criadas", "Crie 20 missões. Você passa a desenhar o jogo.", "plus", "MISSIONS_CREATED", 20, 250),
  ...xpMarks.map((xp) =>
    item(`xp-${xp}`, `${xp.toLocaleString("pt-BR")} XP`, `Junte ${xp.toLocaleString("pt-BR")} XP.`, "spark", "XP_REACHED", xp, Math.round(xp / 50)),
  ),
  ...categories.flatMap(([slug, label]) => [
    item(`${slug}-10`, `10 de ${label}`, `Conclua 10 missões de ${label}.`, "compass", "CATEGORY_COMPLETED", 10, 60, slug),
    item(`${slug}-30`, `30 de ${label}`, `Conclua 30 missões de ${label}.`, "compass", "CATEGORY_COMPLETED", 30, 180, slug),
  ]),
];
