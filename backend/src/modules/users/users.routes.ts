import { Router } from "express";
import { z } from "zod";
import { asyncHandler } from "../../middleware/asyncHandler";
import { currentUserId, requireAuth } from "../../middleware/auth";
import { listAchievements } from "../achievements/achievements.service";
import { listHistory } from "../missions/missions.service";
import * as users from "./users.service";

export const usersRouter = Router();

usersRouter.use(requireAuth);

usersRouter.get(
  "/explore",
  asyncHandler(async (req, res) => {
    res.json({ items: await users.listExploreUsers(currentUserId(req)) });
  }),
);

usersRouter.get(
  "/me",
  asyncHandler(async (req, res) => {
    res.json(await users.getProfile(currentUserId(req)));
  }),
);

usersRouter.patch(
  "/me",
  asyncHandler(async (req, res) => {
    const body = z
      .object({
        name: z.string().trim().min(2).max(80).optional(),
        avatarUrl: z.string().max(500).nullable().optional(),
        fcmToken: z.string().max(512).nullable().optional(),
      })
      .parse(req.body);
    res.json(await users.updateProfile(currentUserId(req), body));
  }),
);

usersRouter.get(
  "/me/preferences",
  asyncHandler(async (req, res) => {
    res.json(await users.getPreferences(currentUserId(req)));
  }),
);

usersRouter.put(
  "/me/preferences",
  asyncHandler(async (req, res) => {
    const body = z
      .object({
        categorySlugs: z.array(z.string()).min(1).max(10),
        availableMinutes: z.number().int().min(10).max(240),
        maxDistanceKm: z.number().min(0.5).max(30).optional(),
        locationEnabled: z.boolean(),
        difficulty: z.enum(["EASY", "MEDIUM", "HARD", "MENTOR"]).nullable().optional(),
        completeOnboarding: z.boolean().optional(),
      })
      .parse(req.body);
    res.json(await users.updatePreferences(currentUserId(req), body));
  }),
);

usersRouter.get(
  "/me/history",
  asyncHandler(async (req, res) => {
    const query = z
      .object({
        page: z.coerce.number().int().min(1).default(1),
        limit: z.coerce.number().int().min(1).max(50).default(20),
      })
      .parse(req.query);
    res.json(await listHistory(currentUserId(req), query.page, query.limit));
  }),
);

usersRouter.get(
  "/me/achievements",
  asyncHandler(async (req, res) => {
    res.json(await listAchievements(currentUserId(req)));
  }),
);
