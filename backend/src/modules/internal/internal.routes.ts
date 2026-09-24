import { Router } from "express";
import { z } from "zod";
import { asyncHandler } from "../../middleware/asyncHandler";
import { requireCron } from "../../middleware/auth";
import { moderateMission } from "../missions/missions.service";
import { runLottery } from "../mentor/mentor.service";

export const internalRouter = Router();

internalRouter.use(requireCron);

internalRouter.post(
  "/mentor/lottery",
  asyncHandler(async (_req, res) => {
    res.json(await runLottery());
  }),
);

internalRouter.post(
  "/missions/:id/moderate",
  asyncHandler(async (req, res) => {
    const body = z
      .object({
        status: z.enum(["ACTIVE", "REJECTED"]),
        reason: z.string().max(300).optional(),
      })
      .parse(req.body);
    res.json(await moderateMission(req.params.id, body.status, body.reason));
  }),
);
