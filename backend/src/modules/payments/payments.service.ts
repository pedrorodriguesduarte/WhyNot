import type { Payment, PaymentProvider } from "@prisma/client";
import { env } from "../../config/env";
import { audit } from "../../lib/audit";
import { getNumber } from "../../lib/config";
import { AppError } from "../../lib/errors";
import { priceDto } from "../../lib/money";
import { prisma } from "../../lib/prisma";
import { getOpenAssignment, markSkipped, toMissionDto } from "../missions/missions.service";
import { activatePremium } from "../mentor/mentor.service";

function providerFromEnv(): PaymentProvider {
  if (env.paymentProvider === "stripe") return "STRIPE";
  if (env.paymentProvider === "mercadopago") return "MERCADOPAGO";
  return "MOCK";
}

function presentPayment(payment: Payment) {
  return {
    id: payment.id,
    type: payment.type,
    status: payment.status,
    provider: payment.provider,
    ...priceDto(payment.amountCents),
    metadata: payment.metadata,
    createdAt: payment.createdAt,
  };
}

function assignmentFromMetadata(payment: Payment) {
  const metadata = payment.metadata as { assignmentId?: string } | null;
  return metadata?.assignmentId;
}

export async function createPayment(userId: string, type: "SKIP" | "MENTOR_PREMIUM", assignmentId?: string) {
  if (type === "SKIP") {
    if (!assignmentId) throw new AppError(400, "VALIDATION_ERROR", "Informe a missão que será pulada.");
    const assignment = await prisma.missionAssignment.findFirst({
      where: { id: assignmentId, userId, status: { in: ["OFFERED", "ACCEPTED"] } },
    });
    if (!assignment) throw new AppError(404, "MISSION_NOT_FOUND", "Missão não encontrada.");
    const pending = await prisma.payment.findMany({
      where: { userId, type: "SKIP", status: "PENDING" },
      orderBy: { createdAt: "desc" },
      take: 10,
    });
    const same = pending.find((item) => assignmentFromMetadata(item) === assignmentId);
    if (same) return { payment: presentPayment(same) };
  }

  if (type === "MENTOR_PREMIUM") {
    const pending = await prisma.payment.findFirst({
      where: { userId, type: "MENTOR_PREMIUM", status: "PENDING" },
      orderBy: { createdAt: "desc" },
    });
    if (pending) return { payment: presentPayment(pending) };
  }

  const amount =
    type === "SKIP"
      ? await getNumber("skip_price_cents", 199)
      : await getNumber("mentor_premium_price_cents", 3990);

  const payment = await prisma.payment.create({
    data: {
      userId,
      type,
      amountCents: amount,
      provider: providerFromEnv(),
      metadata: assignmentId ? { assignmentId } : {},
    },
  });
  audit({ userId, action: "PAYMENT_CREATED", entity: "Payment", entityId: payment.id, metadata: { type, amount } });
  return { payment: presentPayment(payment) };
}

export async function confirmPayment(userId: string, paymentId: string) {
  const payment = await prisma.payment.findFirst({ where: { id: paymentId, userId } });
  if (!payment) throw new AppError(404, "PAYMENT_NOT_FOUND", "Pagamento não encontrado.");

  if (payment.status === "MOCK_CONFIRMED" || payment.status === "PAID") {
    const current = payment.type === "SKIP" ? await getOpenAssignment(userId) : null;
    return {
      payment: presentPayment(payment),
      alreadyConfirmed: true,
      mission: current ? await toMissionDto(current.mission, current) : null,
    };
  }

  if (env.paymentProvider !== "mock") {
    throw new AppError(503, "PAYMENT_UNAVAILABLE", "O pagamento está indisponível. Nenhum valor foi cobrado.");
  }

  const updated = await prisma.payment.update({
    where: { id: payment.id },
    data: { status: "MOCK_CONFIRMED", provider: "MOCK", providerRef: `mock_${payment.id}` },
  });
  audit({ userId, action: "PAYMENT_CONFIRMED", entity: "Payment", entityId: updated.id });

  if (updated.type === "SKIP") {
    const assignmentId = assignmentFromMetadata(updated);
    if (!assignmentId) throw new AppError(400, "VALIDATION_ERROR", "Pagamento sem missão associada.");
    const next = await markSkipped(userId, assignmentId, updated.amountCents, updated.id);
    return { payment: presentPayment(updated), alreadyConfirmed: false, mission: next?.mission ?? null };
  }

  const mentor = await activatePremium(userId, updated.id);
  return { payment: presentPayment(updated), alreadyConfirmed: false, mentor };
}
