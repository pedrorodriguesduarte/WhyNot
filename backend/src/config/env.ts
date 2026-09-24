import dotenv from "dotenv";
import { z } from "zod";

dotenv.config();

const schema = z.object({
  DATABASE_URL: z.string().min(1),
  PORT: z.coerce.number().default(3333),
  NODE_ENV: z.string().default("development"),
  JWT_ACCESS_SECRET: z.string().min(10),
  JWT_REFRESH_SECRET: z.string().min(10),
  JWT_ACCESS_TTL: z.string().default("15m"),
  JWT_REFRESH_TTL_DAYS: z.coerce.number().default(30),
  CORS_ORIGIN: z.string().default("*"),
  CRON_SECRET: z.string().min(8),
  PAYMENT_PROVIDER: z.enum(["mock", "stripe", "mercadopago"]).default("mock"),
  PUBLIC_BASE_URL: z.string().default("http://localhost:3333"),
  UPLOAD_DIR: z.string().default("uploads"),
  FIREBASE_PROJECT_ID: z.string().optional().default(""),
  FIREBASE_CLIENT_EMAIL: z.string().optional().default(""),
  FIREBASE_PRIVATE_KEY: z.string().optional().default(""),
});

const parsed = schema.safeParse(process.env);

if (!parsed.success) {
  console.error("Variáveis de ambiente inválidas. Copie backend/.env.example para backend/.env.");
  console.error(parsed.error.flatten().fieldErrors);
  process.exit(1);
}

export const env = {
  databaseUrl: parsed.data.DATABASE_URL,
  port: parsed.data.PORT,
  nodeEnv: parsed.data.NODE_ENV,
  jwtAccessSecret: parsed.data.JWT_ACCESS_SECRET,
  jwtRefreshSecret: parsed.data.JWT_REFRESH_SECRET,
  jwtAccessTtl: parsed.data.JWT_ACCESS_TTL,
  jwtRefreshTtlDays: parsed.data.JWT_REFRESH_TTL_DAYS,
  corsOrigin: parsed.data.CORS_ORIGIN,
  cronSecret: parsed.data.CRON_SECRET,
  paymentProvider: parsed.data.PAYMENT_PROVIDER,
  publicBaseUrl: parsed.data.PUBLIC_BASE_URL,
  uploadDir: parsed.data.UPLOAD_DIR,
  firebaseProjectId: parsed.data.FIREBASE_PROJECT_ID,
  firebaseClientEmail: parsed.data.FIREBASE_CLIENT_EMAIL,
  firebasePrivateKey: parsed.data.FIREBASE_PRIVATE_KEY,
  isProduction: parsed.data.NODE_ENV === "production",
};
