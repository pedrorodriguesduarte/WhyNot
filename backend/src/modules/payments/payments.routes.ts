import { Router } from "express";
import { z } from "zod";
import { asyncHandler } from "../../middleware/asyncHandler";
import { currentUserId, requireAuth } from "../../middleware/auth";
import * as payments from "./payments.service";

export const paymentsRouter = Router();

paymentsRouter.use(requireAuth);

paymentsRouter.post(
  "/create",
  asyncHandler(async (req, res) => {
    const body = z
      .object({
        type: z.enum(["SKIP", "MENTOR_PREMIUM"]),
        assignmentId: z.string().uuid().optional(),
      })
      .parse(req.body);
    res.status(201).json(await payments.createPayment(currentUserId(req), body.type, body.assignmentId));
  }),
);

paymentsRouter.post(
  "/:id/confirm",
  asyncHandler(async (req, res) => {
    res.json(await payments.confirmPayment(currentUserId(req), req.params.id));
  }),
);
