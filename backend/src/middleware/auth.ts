import type { NextFunction, Request, Response } from "express";
import { env } from "../config/env";
import { AppError } from "../lib/errors";
import { verifyAccessToken } from "../lib/tokens";

export function currentUserId(req: Request) {
  if (!req.userId) throw new AppError(401, "UNAUTHENTICATED", "Faça login para continuar.");
  return req.userId;
}

export function requireAuth(req: Request, _res: Response, next: NextFunction) {
  const header = req.header("authorization");
  if (!header?.startsWith("Bearer ")) {
    next(new AppError(401, "UNAUTHENTICATED", "Faça login para continuar."));
    return;
  }

  try {
    req.userId = verifyAccessToken(header.slice("Bearer ".length).trim());
    next();
  } catch {
    next(new AppError(401, "UNAUTHENTICATED", "Sessão expirada. Entre novamente."));
  }
}

export function requireCron(req: Request, _res: Response, next: NextFunction) {
  if (req.header("x-cron-secret") !== env.cronSecret) {
    next(new AppError(401, "UNAUTHENTICATED", "Credencial interna inválida."));
    return;
  }
  next();
}
