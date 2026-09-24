import crypto from "crypto";
import fs from "fs";
import path from "path";
import { Router, type NextFunction, type Request, type Response } from "express";
import multer from "multer";
import { env } from "../../config/env";
import { AppError } from "../../lib/errors";
import { asyncHandler } from "../../middleware/asyncHandler";
import { requireAuth } from "../../middleware/auth";

const uploadDir = path.resolve(process.cwd(), env.uploadDir);

export function ensureUploadDir() {
  fs.mkdirSync(uploadDir, { recursive: true });
}

const upload = multer({
  storage: multer.diskStorage({
    destination: (_req, _file, callback) => callback(null, uploadDir),
    filename: (_req, file, callback) => {
      const extension = path.extname(file.originalname).toLowerCase();
      const image = [".jpg", ".jpeg", ".png", ".webp"].includes(extension);
      const video = [".mp4", ".mov", ".m4v", ".webm"].includes(extension);
      const safe = image ? extension : video ? extension : ".jpg";
      callback(null, `${crypto.randomUUID()}${safe}`);
    },
  }),
  limits: { fileSize: 25 * 1024 * 1024 },
  fileFilter: (_req, file, callback) => {
    if (
      ["image/jpeg", "image/png", "image/webp", "video/mp4", "video/quicktime", "video/webm"].includes(file.mimetype)
    ) {
      callback(null, true);
      return;
    }
    callback(new AppError(400, "UPLOAD_INVALID", "Envie uma foto ou um vídeo curto."));
  },
});

export const uploadsRouter = Router();

function sendUpload(req: Request, res: Response, next: NextFunction) {
  upload.single("file")(req, res, (error) => {
    if (error) {
      next(error instanceof AppError ? error : new AppError(400, "UPLOAD_INVALID", "Não foi possível enviar o arquivo."));
      return;
    }
    if (!req.file) {
      next(new AppError(400, "UPLOAD_INVALID", "Escolha uma foto ou um vídeo."));
      return;
    }
    res.status(201).json({ url: `/uploads/${req.file.filename}` });
  });
}

uploadsRouter.post(
  "/image",
  requireAuth,
  asyncHandler(async (req, res, next) => {
    sendUpload(req, res, next);
  }),
);
uploadsRouter.post(
  "/media",
  requireAuth,
  asyncHandler(async (req, res, next) => {
    sendUpload(req, res, next);
  }),
);
