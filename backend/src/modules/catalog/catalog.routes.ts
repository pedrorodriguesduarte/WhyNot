import { Router } from "express";
import { z } from "zod";
import { getBoolean, getNumber, xpForDifficulty } from "../../lib/config";
import { priceDto } from "../../lib/money";
import { prisma } from "../../lib/prisma";
import { asyncHandler } from "../../middleware/asyncHandler";
import { requireAuth } from "../../middleware/auth";

export const catalogRouter = Router();

catalogRouter.use(requireAuth);

catalogRouter.get(
  "/categories",
  asyncHandler(async (_req, res) => {
    const categories = await prisma.missionCategory.findMany({
      where: { active: true },
      orderBy: { sortOrder: "asc" },
    });
    res.json(
      categories.map((category) => ({
        id: category.id,
        slug: category.slug,
        name: category.name,
        description: category.description,
        icon: category.icon,
      })),
    );
  }),
);

catalogRouter.get(
  "/config/public",
  asyncHandler(async (_req, res) => {
    const [skip, premium, percent, easy, medium, hard, mentor, creation, video, provider] = await Promise.all([
      getNumber("skip_price_cents", 199),
      getNumber("mentor_premium_price_cents", 3990),
      getNumber("mentor_lottery_percent", 10),
      xpForDifficulty("EASY", 50),
      xpForDifficulty("MEDIUM", 100),
      xpForDifficulty("HARD", 200),
      xpForDifficulty("MENTOR", 300),
      getBoolean("user_mission_creation_enabled", true),
      getBoolean("video_proof_enabled", false),
      Promise.resolve(process.env.PAYMENT_PROVIDER ?? "mock"),
    ]);

    res.json({
      skipPrice: priceDto(skip),
      mentorPremiumPrice: priceDto(premium),
      mentorLotteryPercent: percent,
      xp: { EASY: easy, MEDIUM: medium, HARD: hard, MENTOR: mentor },
      userMissionCreationEnabled: creation,
      videoProofEnabled: video,
      paymentProvider: provider,
    });
  }),
);

catalogRouter.get(
  "/achievements",
  asyncHandler(async (req, res) => {
    const { listAchievements } = await import("../achievements/achievements.service");
    res.json(await listAchievements(req.userId!));
  }),
);
