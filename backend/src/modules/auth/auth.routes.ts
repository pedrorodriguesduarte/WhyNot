import { Router } from "express";
import { z } from "zod";
import { asyncHandler } from "../../middleware/asyncHandler";
import * as auth from "./auth.service";

export const authRouter = Router();

const credentials = {
  email: z.string().trim().toLowerCase().email(),
  password: z.string().min(8).max(72),
};

authRouter.post(
  "/register",
  asyncHandler(async (req, res) => {
    const body = z
      .object({
        name: z.string().trim().min(2).max(80),
        username: z
          .string()
          .trim()
          .toLowerCase()
          .regex(/^[a-z0-9_]{3,20}$/, "Use 3 a 20 caracteres: letras, números ou _"),
        birthDate: z.string().regex(/^\d{4}-\d{2}-\d{2}$/),
        ...credentials,
      })
      .parse(req.body);
    res.status(201).json(await auth.register(body));
  }),
);

authRouter.post(
  "/login",
  asyncHandler(async (req, res) => {
    const body = z.object(credentials).parse(req.body);
    res.json(await auth.login(body.email, body.password, req.ip ?? "local"));
  }),
);

authRouter.post(
  "/refresh",
  asyncHandler(async (req, res) => {
    const body = z.object({ refreshToken: z.string().min(20) }).parse(req.body);
    res.json(await auth.refresh(body.refreshToken));
  }),
);

authRouter.post(
  "/logout",
  asyncHandler(async (req, res) => {
    const body = z.object({ refreshToken: z.string().min(20) }).parse(req.body);
    await auth.logout(body.refreshToken);
    res.status(204).send();
  }),
);

authRouter.post(
  "/forgot-password",
  asyncHandler(async (req, res) => {
    const body = z.object({ email: credentials.email }).parse(req.body);
    res.json(await auth.forgotPassword(body.email));
  }),
);

authRouter.post(
  "/reset-password",
  asyncHandler(async (req, res) => {
    const body = z.object({ token: z.string().min(20), password: credentials.password }).parse(req.body);
    res.json(await auth.resetPassword(body.token, body.password));
  }),
);
