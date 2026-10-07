import { Router } from "express";
import { z } from "zod";
import { resolvePlace } from "../../lib/challenges";
import { parseLocale } from "../../lib/locale";
import { asyncHandler } from "../../middleware/asyncHandler";
import { currentUserId, requireAuth } from "../../middleware/auth";
import * as missions from "./missions.service";

export const missionsRouter = Router();

const missionBody = z
  .object({
    title: z.string().trim().min(5).max(80),
    description: z.string().trim().min(20).max(500),
    categorySlug: z.string().min(2),
    difficulty: z.enum(["EASY", "MEDIUM", "HARD", "MENTOR"]),
    estimatedMinutes: z.number().int().min(5).max(240),
    proofType: z.enum(["PHOTO", "GPS", "CONFIRMATION", "PHOTO_GPS", "VIDEO"]),
    xpReward: z.number().int().positive().optional(),
    latitude: z.number().min(-90).max(90).optional(),
    longitude: z.number().min(-180).max(180).optional(),
    radiusMeters: z.number().int().min(30).max(5000).optional(),
    locationLabel: z.string().trim().max(120).optional(),
    rules: z.string().trim().max(300).optional(),
  })
  .strict();

export type MissionBody = z.infer<typeof missionBody>;

const proofBody = z.object({
  photoUrl: z.string().max(500).optional(),
  videoUrl: z.string().max(500).optional(),
  note: z.string().max(300).optional(),
  latitude: z.number().min(-90).max(90).optional(),
  longitude: z.number().min(-180).max(180).optional(),
  confirmed: z.boolean().optional(),
});

missionsRouter.use(requireAuth);

missionsRouter.get(
  "/random",
  asyncHandler(async (req, res) => {
    res.json(await missions.offerRandom(currentUserId(req)));
  }),
);

missionsRouter.post(
  "/request",
  asyncHandler(async (req, res) => {
    const body = z
      .object({
        minutes: z.number().int().min(5).max(90),
        place: z.string().min(2).max(32),
        difficulty: z.enum(["EASY", "MEDIUM", "HARD"]),
      })
      .parse(req.body);
    const place = resolvePlace(body.place);
    if (!place) {
      res.status(400).json({ error: { code: "INVALID_PLACE", message: "Unknown place." } });
      return;
    }
    res.json(await missions.requestMission(currentUserId(req), {
      minutes: body.minutes,
      place,
      difficulty: body.difficulty,
      locale: parseLocale(req.headers["accept-language"]),
    }));
  }),
);

missionsRouter.get(
  "/active",
  asyncHandler(async (req, res) => {
    const open = await missions.listOpenAssignments(currentUserId(req));
    const items = await Promise.all(open.map((row) => missions.toMissionDto(row.mission, row)));
    res.json({ mission: items[0] ?? null, items });
  }),
);

missionsRouter.get(
  "/created",
  asyncHandler(async (req, res) => {
    res.json(await missions.listCreated(currentUserId(req)));
  }),
);

missionsRouter.get(
  "/reviews",
  asyncHandler(async (req, res) => {
    res.json(await missions.listPendingReviews(currentUserId(req)));
  }),
);

missionsRouter.post(
  "/reviews/:assignmentId",
  asyncHandler(async (req, res) => {
    const body = z.object({ decision: z.enum(["APPROVED", "REJECTED"]) }).parse(req.body);
    res.json(await missions.reviewSubmission(currentUserId(req), req.params.assignmentId, body.decision));
  }),
);

missionsRouter.get(
  "/explore",
  asyncHandler(async (req, res) => {
    const query = z
      .object({
        category: z.string().optional(),
        source: z.enum(["SYSTEM", "USER", "MENTOR"]).optional(),
        sort: z.enum(["hard", "popular", "rated"]).optional(),
        page: z.coerce.number().int().min(1).default(1),
        limit: z.coerce.number().int().min(1).max(50).default(20),
      })
      .parse(req.query);
    res.json(await missions.listExplore(query));
  }),
);

missionsRouter.post(
  "/create",
  asyncHandler(async (req, res) => {
    const body = missionBody.parse(req.body);
    res.status(201).json(await missions.createUserMission(currentUserId(req), body, false));
  }),
);

missionsRouter.get(
  "/:id",
  asyncHandler(async (req, res) => {
    res.json(await missions.getMission(currentUserId(req), req.params.id));
  }),
);

missionsRouter.post(
  "/:id/offer",
  asyncHandler(async (req, res) => {
    res.json(await missions.offerCatalogMission(currentUserId(req), req.params.id));
  }),
);

missionsRouter.post(
  "/:id/accept",
  asyncHandler(async (req, res) => {
    res.json(await missions.acceptMission(currentUserId(req), req.params.id));
  }),
);

missionsRouter.post(
  "/:id/rate",
  asyncHandler(async (req, res) => {
    const body = z.object({ rating: z.number().int().min(1).max(5) }).parse(req.body);
    res.json(await missions.rateCompletion(currentUserId(req), req.params.id, body.rating));
  }),
);

missionsRouter.post(
  "/:id/complete",
  asyncHandler(async (req, res) => {
    const body = proofBody.parse(req.body);
    res.json(await missions.completeMission(currentUserId(req), req.params.id, body));
  }),
);

missionsRouter.post(
  "/:id/skip",
  asyncHandler(async (req, res) => {
    const { createPayment } = await import("../payments/payments.service");
    const open = await missions.listOpenAssignments(currentUserId(req));
    const requested = req.params.id;
    const assignment = open.find((item) => item.id === requested || item.missionId === requested);
    if (!assignment) {
      res.status(404).json({ error: { code: "MISSION_NOT_FOUND", message: "Missão não encontrada." } });
      return;
    }
    res.status(201).json(await createPayment(currentUserId(req), "SKIP", assignment.id));
  }),
);
