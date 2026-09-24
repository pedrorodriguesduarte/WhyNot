export const APP_LOCALES = ["en", "pt", "es"] as const;
export type AppLocale = (typeof APP_LOCALES)[number];

export function parseLocale(raw?: string | string[]): AppLocale {
  const header = Array.isArray(raw) ? raw[0] : raw;
  const tag = (header ?? "en").toLowerCase();
  if (tag.includes("pt")) return "pt";
  if (tag.includes("es")) return "es";
  return "en";
}

export function pickCopy<T extends Record<AppLocale, string>>(locale: AppLocale, copy: T) {
  return copy[locale] ?? copy.en;
}
