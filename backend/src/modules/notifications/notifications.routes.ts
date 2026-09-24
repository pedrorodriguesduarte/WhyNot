import { Router } from "express";
import { z } from "zod";
import { prisma } from "../../lib/prisma";
import { asyncHandler } from "../../middleware/asyncHandler";
import { currentUserId, requireAuth } from "../../middleware/auth";

export const notificationsRouter = Router();

notificationsRouter.use(requireAuth);

notificationsRouter.get(
  "/",
  asyncHandler(async (req, res) => {
    const items = await prisma.notification.findMany({
      where: { userId: currentUserId(req) },
      orderBy: { createdAt: "desc" },
      take: 50,
    });
    res.json(
      items.map((item) => ({
        id: item.id,
        title: item.title,
        body: item.body,
        type: item.type,
        readAt: item.readAt,
        data: item.data,
        createdAt: item.createdAt,
      })),
    );
  }),
);

notificationsRouter.patch(
  "/:id/read",
  asyncHandler(async (req, res) => {
    const params = z.object({ id: z.string().uuid() }).parse(req.params);
    const updated = await prisma.notification.updateMany({
      where: { id: params.id, userId: currentUserId(req) },
      data: { readAt: new Date() },
    });
    res.json({ updated: updated.count > 0 });
  }),
);
