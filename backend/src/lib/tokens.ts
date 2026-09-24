import crypto from "crypto";
import jwt, { type SignOptions } from "jsonwebtoken";
import { env } from "../config/env";

export function signAccessToken(userId: string) {
  const options: SignOptions = { expiresIn: env.jwtAccessTtl as SignOptions["expiresIn"] };
  return jwt.sign({ sub: userId, type: "access" }, env.jwtAccessSecret, options);
}

export function verifyAccessToken(token: string) {
  const payload = jwt.verify(token, env.jwtAccessSecret) as { sub?: string; type?: string };
  if (!payload.sub || payload.type !== "access") {
    throw new Error("Token inválido");
  }
  return payload.sub;
}

export function createOpaqueToken() {
  return crypto.randomBytes(32).toString("hex");
}

export function hashToken(token: string) {
  return crypto.createHash("sha256").update(token).digest("hex");
}

export function refreshExpiry() {
  return new Date(Date.now() + env.jwtRefreshTtlDays * 24 * 60 * 60 * 1000);
}
