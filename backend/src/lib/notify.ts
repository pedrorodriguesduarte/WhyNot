import { Prisma } from "@prisma/client";
import { sendPush } from "./fcm";
import { prisma } from "./prisma";

export async function notifyUser(input: {
  userId: string;
  title: string;
  body: string;
  type: string;
  data?: Prisma.InputJsonValue;
}) {
  const notification = await prisma.notification.create({
    data: {
      userId: input.userId,
      title: input.title,
      body: input.body,
      type: input.type,
      data: input.data,
    },
  });

  const user = await prisma.user.findUnique({
    where: { id: input.userId },
    select: { fcmToken: true },
  });

  if (user?.fcmToken) {
    const data: Record<string, string> = { type: input.type, notificationId: notification.id };
    await sendPush(user.fcmToken, input.title, input.body, data).catch(() => undefined);
  }

  return notification;
}
