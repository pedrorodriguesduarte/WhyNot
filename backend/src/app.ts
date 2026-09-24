import path from "path";
import cors from "cors";
import express from "express";
import { env } from "./config/env";
import { errorHandler } from "./middleware/errorHandler";
import { authRouter } from "./modules/auth/auth.routes";
import { catalogRouter } from "./modules/catalog/catalog.routes";
import { internalRouter } from "./modules/internal/internal.routes";
import { mentorRouter } from "./modules/mentor/mentor.routes";
import { missionsRouter } from "./modules/missions/missions.routes";
import { notificationsRouter } from "./modules/notifications/notifications.routes";
import { paymentsRouter } from "./modules/payments/payments.routes";
import { uploadsRouter } from "./modules/uploads/uploads.routes";
import { usersRouter } from "./modules/users/users.routes";

export const app = express();

app.use(
  cors({
    origin: env.corsOrigin === "*" ? true : env.corsOrigin.split(",").map((item) => item.trim()),
  }),
);
app.use(express.json({ limit: "1mb" }));
app.use("/uploads", express.static(path.resolve(process.cwd(), env.uploadDir)));

app.get("/health", (_req, res) => {
  res.json({ ok: true, service: "why-not-api" });
});

app.use("/auth", authRouter);
app.use("/users", usersRouter);
app.use("/missions", missionsRouter);
app.use("/mentor", mentorRouter);
app.use("/payments", paymentsRouter);
app.use("/notifications", notificationsRouter);
app.use("/uploads", uploadsRouter);
app.use("/internal", internalRouter);
app.use(catalogRouter);

app.use((_req, res) => {
  res.status(404).json({ error: { code: "NOT_FOUND", message: "Rota não encontrada." } });
});

app.use(errorHandler);
