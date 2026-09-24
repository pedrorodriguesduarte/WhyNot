import { Prisma } from "@prisma/client";
import { prisma } from "./prisma";

export function audit(entry: {
  userId?: string | null;
  action: string;
  entity: string;
  entityId?: string | null;
  metadata?: Prisma.InputJsonValue;
}) {
  prisma.auditLog
    .create({
      data: {
        userId: entry.userId ?? null,
        action: entry.action,
        entity: entry.entity,
        entityId: entry.entityId ?? null,
        metadata: entry.metadata,
      },
    })
    .catch((error) => {
      console.error("Falha ao gravar auditoria", error);
    });
}
