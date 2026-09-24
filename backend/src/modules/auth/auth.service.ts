import { Prisma } from "@prisma/client";
import { env } from "../../config/env";
import { audit } from "../../lib/audit";
import { AppError } from "../../lib/errors";
import { notifyUser } from "../../lib/notify";
import { hashPassword, verifyPassword } from "../../lib/password";
import { prisma } from "../../lib/prisma";
import { createOpaqueToken, hashToken, refreshExpiry, signAccessToken } from "../../lib/tokens";
import { presentUser } from "../users/users.service";

const attempts = new Map<string, { count: number; resetAt: number }>();

function assertAge(birthDate: Date) {
  const limit = new Date();
  limit.setUTCFullYear(limit.getUTCFullYear() - 13);
  if (birthDate > limit) {
    throw new AppError(400, "VALIDATION_ERROR", "É preciso ter pelo menos 13 anos.");
  }
  const oldest = new Date();
  oldest.setUTCFullYear(oldest.getUTCFullYear() - 120);
  if (birthDate < oldest) {
    throw new AppError(400, "VALIDATION_ERROR", "Confira a data de nascimento.");
  }
}

function parseDate(value: string) {
  const [year, month, day] = value.split("-").map(Number);
  return new Date(Date.UTC(year, month - 1, day));
}

function guardLogin(key: string) {
  const current = attempts.get(key);
  if (current && current.resetAt > Date.now() && current.count >= 10) {
    throw new AppError(429, "TOO_MANY_ATTEMPTS", "Muitas tentativas. Espere alguns minutos.");
  }
}

function registerFailure(key: string) {
  const current = attempts.get(key);
  if (!current || current.resetAt < Date.now()) {
    attempts.set(key, { count: 1, resetAt: Date.now() + 15 * 60 * 1000 });
    return;
  }
  current.count += 1;
}

function issueTokens(userId: string) {
  return { accessToken: signAccessToken(userId), refreshToken: createOpaqueToken() };
}

async function persistRefresh(userId: string, refreshToken: string) {
  await prisma.refreshToken.create({
    data: { userId, tokenHash: hashToken(refreshToken), expiresAt: refreshExpiry() },
  });
}

function uniqueConflict(error: unknown): never {
  if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === "P2002") {
    const target = String(error.meta?.target ?? "");
    if (target.includes("email")) throw new AppError(409, "EMAIL_TAKEN", "Esse e-mail já está em uso.");
    if (target.includes("username")) throw new AppError(409, "USERNAME_TAKEN", "Esse nome de usuário já está em uso.");
  }
  throw error;
}

export async function register(input: {
  name: string;
  username: string;
  email: string;
  password: string;
  birthDate: string;
}) {
  const birthDate = parseDate(input.birthDate);
  assertAge(birthDate);
  const passwordHash = await hashPassword(input.password);

  try {
    const user = await prisma.user.create({
      data: {
        name: input.name.trim(),
        username: input.username,
        email: input.email,
        passwordHash,
        birthDate,
        preference: { create: {} },
      },
    });
    const tokens = issueTokens(user.id);
    await persistRefresh(user.id, tokens.refreshToken);
    await notifyUser({
      userId: user.id,
      type: "SYSTEM",
      title: "WHY NOT?",
      body: "Sua conta está pronta. Escolha o que você topa experimentar.",
    });
    audit({ userId: user.id, action: "REGISTER", entity: "User", entityId: user.id });
    return { user: await presentUser(user, null), tokens: { ...tokens, expiresIn: env.jwtAccessTtl } };
  } catch (error) {
    uniqueConflict(error);
  }
}

export async function login(email: string, password: string, ip: string) {
  const key = `${email}:${ip}`;
  guardLogin(key);
  const user = await prisma.user.findUnique({ where: { email } });
  const valid = user ? await verifyPassword(password, user.passwordHash) : false;
  if (!user || !valid) {
    registerFailure(key);
    throw new AppError(401, "INVALID_CREDENTIALS", "E-mail ou senha incorretos.");
  }
  attempts.delete(key);
  const tokens = issueTokens(user.id);
  await persistRefresh(user.id, tokens.refreshToken);
  audit({ userId: user.id, action: "LOGIN", entity: "User", entityId: user.id });
  return { user: await presentUser(user), tokens: { ...tokens, expiresIn: env.jwtAccessTtl } };
}

export async function refresh(refreshToken: string) {
  const stored = await prisma.refreshToken.findUnique({ where: { tokenHash: hashToken(refreshToken) } });
  if (!stored || stored.revokedAt || stored.expiresAt.getTime() < Date.now()) {
    throw new AppError(401, "UNAUTHENTICATED", "Sessão expirada. Entre novamente.");
  }
  await prisma.refreshToken.update({ where: { id: stored.id }, data: { revokedAt: new Date() } });
  const tokens = issueTokens(stored.userId);
  await persistRefresh(stored.userId, tokens.refreshToken);
  const user = await prisma.user.findUniqueOrThrow({ where: { id: stored.userId } });
  return { user: await presentUser(user), tokens: { ...tokens, expiresIn: env.jwtAccessTtl } };
}

export async function logout(refreshToken: string) {
  await prisma.refreshToken.updateMany({
    where: { tokenHash: hashToken(refreshToken), revokedAt: null },
    data: { revokedAt: new Date() },
  });
}

export async function forgotPassword(email: string) {
  const message = "Se o e-mail existir, enviaremos as instruções de recuperação.";
  const user = await prisma.user.findUnique({ where: { email } });
  if (!user) return { message };

  const resetToken = createOpaqueToken();
  await prisma.passwordResetToken.create({
    data: {
      userId: user.id,
      tokenHash: hashToken(resetToken),
      expiresAt: new Date(Date.now() + 30 * 60 * 1000),
    },
  });
  audit({ userId: user.id, action: "PASSWORD_RESET_REQUEST", entity: "User", entityId: user.id });

  if (env.isProduction) return { message };
  return { message, resetToken };
}

export async function resetPassword(token: string, password: string) {
  const stored = await prisma.passwordResetToken.findUnique({ where: { tokenHash: hashToken(token) } });
  if (!stored || stored.usedAt || stored.expiresAt.getTime() < Date.now()) {
    throw new AppError(400, "RESET_TOKEN_INVALID", "Esse link de recuperação não é mais válido.");
  }
  await prisma.user.update({
    where: { id: stored.userId },
    data: { passwordHash: await hashPassword(password) },
  });
  await prisma.passwordResetToken.update({ where: { id: stored.id }, data: { usedAt: new Date() } });
  await prisma.refreshToken.updateMany({
    where: { userId: stored.userId, revokedAt: null },
    data: { revokedAt: new Date() },
  });
  audit({ userId: stored.userId, action: "PASSWORD_RESET", entity: "User", entityId: stored.userId });
  return { message: "Senha atualizada. Entre com a nova senha." };
}
