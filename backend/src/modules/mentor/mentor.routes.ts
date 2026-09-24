import { Router } from "express";
import { z } from "zod";
import { asyncHandler } from "../../middleware/asyncHandler";
import { currentUserId, requireAuth } from "../../middleware/auth";
import { createUserMission, listMentorChallenges, listPendingReviews, reviewSubmission } from "../missions/missions.service";
import * as mentor from "./mentor.service";

export const mentorRouter = Router();

mentorRouter.use(requireAuth);

mentorRouter.get(
  "/mentors",
  asyncHandler(async (_req, res) => {
    res.json(await mentor.listActiveMentors());
  }),
);

mentorRouter.get(
  "/status",
  asyncHandler(async (req, res) => {
    res.json(await mentor.mentorStatus(currentUserId(req)));
  }),
);

mentorRouter.post(
  "/apply",
  asyncHandler(async (req, res) => {
    const { createPayment } = await import("../payments/payments.service");
    res.status(201).json(await createPayment(currentUserId(req), "MENTOR_PREMIUM"));
  }),
);

mentorRouter.get(
  "/reviews",
  asyncHandler(async (req, res) => {
    res.json(await listPendingReviews(currentUserId(req)));
  }),
);

mentorRouter.post(
  "/reviews/:assignmentId",
  asyncHandler(async (req, res) => {
    const body = z.object({ decision: z.enum(["APPROVED", "REJECTED"]) }).parse(req.body);
    res.json(await reviewSubmission(currentUserId(req), req.params.assignmentId, body.decision));
  }),
);

mentorRouter.get(
  "/challenges",
  asyncHandler(async (_req, res) => {
    res.json(await listMentorChallenges());
  }),
);

mentorRouter.post(
  "/challenge",
  asyncHandler(async (req, res) => {
    const body = z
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
      .parse(req.body);
    res.status(201).json(await createUserMission(currentUserId(req), body, true));
  }),
);
