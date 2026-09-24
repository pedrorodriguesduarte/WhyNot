import { PrismaClient, type Difficulty, type ProofType } from "@prisma/client";
import bcrypt from "bcryptjs";
import { ACHIEVEMENT_CATALOG } from "../src/modules/achievements/catalog";
import { CONFIG_DEFAULTS } from "../src/config/defaults";
import { progressFromTotalXp } from "../src/lib/xp";

const prisma = new PrismaClient();
const password = "whynot123";
const levelBase = 400;
const levelStep = 100;

const categories = [
  ["exploracao", "Exploração", "Lugares novos e caminhos diferentes.", "compass"],
  ["fitness", "Fitness", "Movimento simples, fora do sofá.", "dumbbell"],
  ["social", "Social", "Gente de verdade, sem roteiro.", "users"],
  ["criatividade", "Criatividade", "Fazer alguma coisa com as mãos.", "spark"],
  ["comida", "Comida", "Provar o que você sempre deixa passar.", "utensils"],
  ["cidade", "Cidade", "Olhar para a rua com atenção.", "building"],
  ["coragem", "Coragem", "Um passo pequeno que você está adiando.", "zap"],
  ["fotografia", "Fotografia", "Ver uma coisa e guardar o olhar.", "camera"],
  ["natureza", "Natureza", "Céu, água, planta, ar livre.", "tree"],
  ["aleatorio", "Aleatório", "Sem tema. Só topar.", "shuffle"],
] as const;

const missions: Array<{
  code: string;
  title: string;
  description: string;
  category: string;
  difficulty: Difficulty;
  minutes: number;
  proof: ProofType;
  source?: "SYSTEM" | "USER" | "MENTOR";
  mentor?: boolean;
  rules?: string;
}> = [
  ["001", "Ache um lugar novo", "Você tem 45 minutos. Encontre um lugar que você nunca visitou e fotografe algo interessante.", "exploracao", "EASY", 45, "PHOTO"],
  ["002", "Peça o que você nunca pede", "Escolha um lugar de comida e peça algo que ainda não experimentou. Registre o prato.", "comida", "EASY", 30, "PHOTO"],
  ["003", "Vinte flexões ao ar livre", "Faça 20 flexões em um parque, praça ou calçada larga. Fotografe o lugar, não precisa aparecer o seu rosto.", "fitness", "MEDIUM", 20, "PHOTO"],
  ["004", "Diga oi de verdade", "Cumprimente alguém com educação e pergunte como foi o dia. Sem pressa e sem invadir o espaço da pessoa.", "social", "EASY", 15, "CONFIRMATION"],
  ["005", "Caça à textura", "Encontre uma textura interessante — parede, folha, tecido, piso — e fotografe de perto.", "fotografia", "EASY", 20, "PHOTO"],
  ["006", "Quinze minutos sem fone", "Caminhe 15 minutos sem fone e sem rolagem. Quando voltar, confirme a missão.", "cidade", "EASY", 20, "CONFIRMATION"],
  ["007", "Arte na rua", "Ache um mural, um grafite ou um cartaz feito à mão. Fotografe a obra, não as pessoas.", "cidade", "MEDIUM", 40, "PHOTO"],
  ["008", "Cinco minutos de céu", "Pare em um lugar aberto e olhe o céu por cinco minutos. Escreva uma frase sobre o que viu.", "natureza", "EASY", 15, "CONFIRMATION"],
  ["009", "Peça uma indicação", "Pergunte a alguém do lugar qual prato ou bebida eles indicam e experimente.", "comida", "MEDIUM", 40, "PHOTO"],
  ["010", "Desenhe por dez minutos", "Desenhe qualquer coisa durante dez minutos, no papel ou no celular, e fotografe o resultado.", "criatividade", "EASY", 15, "PHOTO"],
  ["011", "Uma rua que você não conhece", "Entre em uma rua ou viela pública que você nunca percorreu e registre sua localização.", "exploracao", "MEDIUM", 40, "PHOTO_GPS"],
  ["012", "Uma gentileza discreta", "Faça algo útil para alguém sem transformar isso em palco. Confirme quando terminar.", "social", "EASY", 20, "CONFIRMATION"],
  ["013", "De baixo para cima", "Fotografe um prédio, uma árvore ou um poste a partir de um ângulo baixo.", "fotografia", "MEDIUM", 25, "PHOTO"],
  ["014", "Suba alguma coisa", "Suba uma escada ou uma ladeira em passo constante. Fotografe a vista lá de cima, em local público.", "fitness", "MEDIUM", 25, "PHOTO"],
  ["015", "Café em outro balcão", "Tome um café, chá ou suco em um lugar onde você nunca tenha sentado.", "comida", "EASY", 25, "PHOTO"],
  ["016", "Banco de praça", "Sente em um banco por dez minutos e observe a rua sem o celular na mão.", "cidade", "EASY", 15, "CONFIRMATION"],
  ["017", "Ache água", "Encontre um chafariz, rio, lago ou o mar em área pública e registre o ponto.", "natureza", "MEDIUM", 45, "PHOTO_GPS"],
  ["018", "Uma frase no papel", "Escreva uma frase sobre o seu dia em um papel e fotografe só o texto.", "criatividade", "EASY", 15, "PHOTO"],
  ["019", "Pergunte no comércio", "Converse rapidamente com alguém que trabalha em um comércio local. Pergunte o que está saindo mais hoje.", "social", "MEDIUM", 25, "CONFIRMATION"],
  ["020", "A primeira coisa amarela", "Saia e fotografe a primeira coisa amarela que chamar a sua atenção.", "aleatorio", "EASY", 15, "PHOTO"],
  ["021", "Marque um ponto a pé", "Caminhe até um lugar público que você escolheu agora e registre a localização.", "exploracao", "HARD", 50, "GPS"],
  ["022", "Dez minutos de movimento", "Faça dez minutos de agachamento, prancha ou caminhada rápida. Fotografe onde você treinou.", "fitness", "HARD", 20, "PHOTO"],
  ["023", "A mensagem adiada", "Envie uma mensagem honesta para alguém que você admira e diga o motivo. Confirme sem mostrar a conversa.", "coragem", "MEDIUM", 20, "CONFIRMATION"],
  ["024", "Verde inesperado", "Encontre uma planta em um lugar onde você não esperava ver verde e fotografe.", "natureza", "EASY", 20, "PHOTO"],
  ["025", "Luz e sombra", "Fotografe um contraste forte de luz e sombra na cidade.", "fotografia", "MEDIUM", 30, "PHOTO"],
  ["026", "O som da rua", "Quando o vídeo estiver disponível, grave 15 segundos de um som urbano. Por enquanto esta missão fica guardada.", "criatividade", "MEDIUM", 20, "VIDEO"],
].map(([code, title, description, category, difficulty, minutes, proof]) => ({
  code,
  title,
  description,
  category,
  difficulty: difficulty as Difficulty,
  minutes: minutes as number,
  proof: proof as ProofType,
}));

const xpOf = (difficulty: Difficulty) => ({ EASY: 50, MEDIUM: 100, HARD: 200, MENTOR: 350 })[difficulty];

async function wipe() {
  await prisma.userAchievement.deleteMany();
  await prisma.notification.deleteMany();
  await prisma.auditLog.deleteMany();
  await prisma.missionProof.deleteMany();
  await prisma.missionCompletion.deleteMany();
  await prisma.skipTransaction.deleteMany();
  await prisma.missionAssignment.deleteMany();
  await prisma.userCreatedMission.deleteMany();
  await prisma.mentorSelectionEntry.deleteMany();
  await prisma.mentorSelection.deleteMany();
  await prisma.mentor.deleteMany();
  await prisma.payment.deleteMany();
  await prisma.mission.deleteMany();
  await prisma.userPreferenceCategory.deleteMany();
  await prisma.userPreference.deleteMany();
  await prisma.refreshToken.deleteMany();
  await prisma.passwordResetToken.deleteMany();
  await prisma.user.deleteMany();
  await prisma.achievement.deleteMany();
  await prisma.missionCategory.deleteMany();
  await prisma.appConfig.deleteMany();
}

async function main() {
  await wipe();

  for (const item of CONFIG_DEFAULTS) {
    await prisma.appConfig.create({ data: item });
  }

  const categoryRows = new Map<string, string>();
  for (const [index, [slug, name, description, icon]] of categories.entries()) {
    const row = await prisma.missionCategory.create({
      data: { slug, name, description, icon, sortOrder: index + 1 },
    });
    categoryRows.set(slug, row.id);
  }

  const achievementRows = new Map<string, string>();
  for (const entry of ACHIEVEMENT_CATALOG) {
    const row = await prisma.achievement.create({ data: entry });
    achievementRows.set(entry.slug, row.id);
  }

  const passwordHash = await bcrypt.hash(password, 10);
  const people = [
    ["Ana Duarte", "ana", "ana@whynot.app", 550, 6],
    ["Leo Martins", "leo", "leo@whynot.app", 1200, 0],
    ["Bia Nunes", "bia", "bia@whynot.app", 0, 0],
    ["Caio Lima", "caio", "caio@whynot.app", 0, 0],
    ["Davi Rocha", "davi", "davi@whynot.app", 0, 0],
    ["Eva Pinto", "eva", "eva@whynot.app", 0, 0],
    ["Gael Souza", "gael", "gael@whynot.app", 0, 0],
    ["Helena Dias", "helena", "helena@whynot.app", 0, 0],
    ["Igor Teixeira", "igor", "igor@whynot.app", 0, 0],
    ["Julia Campos", "julia", "julia@whynot.app", 0, 0],
  ] as const;

  const users = new Map<string, string>();
  for (const [name, username, email, xp, completed] of people) {
    const progress = progressFromTotalXp(xp, levelBase, levelStep);
    const user = await prisma.user.create({
      data: {
        name,
        username,
        email,
        passwordHash,
        birthDate: new Date(Date.UTC(1998, 4, 12)),
        xp,
        level: progress.level,
        completedMissionsCount: completed,
        onboardingCompleted: true,
      },
    });
    users.set(username, user.id);
  }

  const preferenceSets = [
    ["exploracao", "fotografia", "cidade", "comida"],
    ["fitness", "coragem", "exploracao", "social"],
    ["criatividade", "comida", "social", "aleatorio"],
    ["natureza", "cidade", "exploracao", "fitness"],
  ];

  let cursor = 0;
  for (const userId of users.values()) {
    const slugs = preferenceSets[cursor % preferenceSets.length];
    cursor += 1;
    const preference = await prisma.userPreference.create({
      data: { userId, availableMinutes: 90, locationEnabled: false, maxDistanceKm: 3 },
    });
    await prisma.userPreferenceCategory.createMany({
      data: slugs.map((slug) => ({ preferenceId: preference.id, categoryId: categoryRows.get(slug)! })),
    });
  }

  const missionRows = new Map<string, { id: string; xp: number; title: string; category: string; difficulty: Difficulty; proof: ProofType }>();
  for (const mission of missions) {
    const flags = {
      requiresPhoto: mission.proof === "PHOTO" || mission.proof === "PHOTO_GPS",
      requiresGps: mission.proof === "GPS" || mission.proof === "PHOTO_GPS",
    };
    const row = await prisma.mission.create({
      data: {
        code: mission.code,
        title: mission.title,
        description: mission.description,
        categoryId: categoryRows.get(mission.category)!,
        difficulty: mission.difficulty,
        estimatedMinutes: mission.minutes,
        xpReward: xpOf(mission.difficulty),
        proofType: mission.proof,
        ...flags,
        source: "SYSTEM",
        status: "ACTIVE",
      },
    });
    missionRows.set(mission.code, {
      id: row.id,
      xp: xpOf(mission.difficulty),
      title: mission.title,
      category: mission.category,
      difficulty: mission.difficulty,
      proof: mission.proof,
    });
  }

  const anaId = users.get("ana")!;
  const anaDone = ["001", "002", "005", "003", "007", "022"];
  for (const [index, code] of anaDone.entries()) {
    const mission = missionRows.get(code)!;
    const when = new Date(Date.now() - (anaDone.length - index) * 24 * 60 * 60 * 1000);
    const categoryName = categories.find((item) => item[0] === mission.category)?.[1] ?? mission.category;
    const assignment = await prisma.missionAssignment.create({
      data: {
        userId: anaId,
        missionId: mission.id,
        status: "COMPLETED",
        offeredAt: when,
        acceptedAt: when,
        completedAt: when,
        xpAwarded: mission.xp,
      },
    });
    await prisma.missionProof.create({
      data: {
        assignmentId: assignment.id,
        userId: anaId,
        type: mission.proof,
        note: "Comprovação de exemplo do seed.",
        photoUrl: mission.proof === "PHOTO" || mission.proof === "PHOTO_GPS" ? null : null,
      },
    });
    await prisma.missionCompletion.create({
      data: {
        userId: anaId,
        missionId: mission.id,
        assignmentId: assignment.id,
        xpAwarded: mission.xp,
        categoryName,
        difficulty: mission.difficulty,
        missionCode: code,
        missionTitle: mission.title,
        completedAt: when,
      },
    });
  }

  const leoId = users.get("leo")!;
  const mentorMission = await prisma.mission.create({
    data: {
      code: "027",
      title: "Dez flexões no parque",
      description: "Vá até um parque público, faça 10 flexões com segurança e fotografe o lugar.",
      categoryId: categoryRows.get("fitness")!,
      difficulty: "MENTOR",
      estimatedMinutes: 30,
      xpReward: 350,
      proofType: "PHOTO",
      requiresPhoto: true,
      source: "MENTOR",
      status: "ACTIVE",
      createdById: leoId,
      isMentorChallenge: true,
      rules: "Use um espaço público, pare se sentir dor e não filme outras pessoas.",
    },
  });
  await prisma.userCreatedMission.create({
    data: { missionId: mentorMission.id, userId: leoId, moderationStatus: "approved", reviewedAt: new Date() },
  });
  await prisma.user.update({ where: { id: leoId }, data: { createdMissionsCount: 1 } });
  await prisma.mentor.create({
    data: {
      userId: leoId,
      type: "PREMIUM",
      status: "ACTIVE",
      startsAt: new Date(),
      endsAt: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000),
    },
  });

  const biaId = users.get("bia")!;
  const biaMission = await prisma.mission.create({
    data: {
      code: "028",
      title: "Fotografe uma porta antiga",
      description: "Encontre uma porta, portão ou fachada antiga em via pública e faça uma foto frontal.",
      categoryId: categoryRows.get("fotografia")!,
      difficulty: "EASY",
      estimatedMinutes: 30,
      xpReward: 40,
      proofType: "PHOTO",
      requiresPhoto: true,
      source: "USER",
      status: "ACTIVE",
      createdById: biaId,
    },
  });
  await prisma.userCreatedMission.create({
    data: { missionId: biaMission.id, userId: biaId, moderationStatus: "approved", reviewedAt: new Date() },
  });
  await prisma.user.update({ where: { id: biaId }, data: { createdMissionsCount: 1 } });

  await prisma.userAchievement.createMany({
    data: [
      { userId: anaId, achievementId: achievementRows.get("primeira-missao")! },
      { userId: leoId, achievementId: achievementRows.get("mentor")! },
      { userId: leoId, achievementId: achievementRows.get("primeira-criada")! },
      { userId: biaId, achievementId: achievementRows.get("primeira-criada")! },
    ],
  });

  await prisma.notification.createMany({
    data: [
      {
        userId: anaId,
        type: "SYSTEM",
        title: "Tem uma missão esperando por você.",
        body: "Abra o WHY NOT e veja o que a cidade pede hoje.",
      },
      {
        userId: anaId,
        type: "ACHIEVEMENT",
        title: "Você desbloqueou uma conquista",
        body: "Primeira Missão",
      },
      {
        userId: leoId,
        type: "MENTOR",
        title: "Você é Mentor WHY NOT",
        body: "Seu selo de mentor está ativo. Crie um desafio para a comunidade.",
      },
    ],
  });

  console.log("Seed concluído. Entre com ana@whynot.app ou leo@whynot.app / whynot123");
}

main()
  .catch((error) => {
    console.error(error);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
