const BLOCKED_PHRASES = [
  "invadir",
  "pule o muro",
  "pular o muro",
  "entre escondido",
  "invada",
  "arma de fogo",
  "pistola",
  "revolver",
  "fuzil",
  "coquetel molotov",
  "bomba caseira",
  "explosivo",
  "suicidio",
  "se mate",
  "autolesao",
  "se corte",
  "assaltar",
  "roubar",
  "furtar",
  "agredir",
  "espancar",
  "sem consentimento",
  "filme alguem sem",
  "dirija bebado",
  "dirija embriagado",
  "subir no telhado",
  "pular de altura",
  "self-harm",
  "suicide",
  "trespass",
  "gun",
  "weapon",
];

function normalize(text: string) {
  return text
    .toLowerCase()
    .normalize("NFD")
    .replace(/\p{M}/gu, "");
}

export function reviewMissionText(parts: string[]) {
  const haystack = normalize(parts.filter(Boolean).join(" \n "));
  const hit = BLOCKED_PHRASES.find((phrase) => haystack.includes(normalize(phrase)));
  if (!hit) return { ok: true as const };
  return {
    ok: false as const,
    reason: "Conteúdo bloqueado pela revisão de segurança.",
  };
}
