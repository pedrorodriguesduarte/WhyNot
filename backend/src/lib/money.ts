export function formatBrlFromCents(cents: number) {
  const negative = cents < 0;
  const abs = Math.abs(Math.round(cents));
  const reais = Math.floor(abs / 100);
  const frac = String(abs % 100).padStart(2, "0");
  const reaisFmt = reais.toString().replace(/\B(?=(\d{3})+(?!\d))/g, ".");
  return `${negative ? "-" : ""}R$ ${reaisFmt},${frac}`;
}

export function priceDto(amountCents: number) {
  return {
    amountCents,
    currency: "BRL",
    label: formatBrlFromCents(amountCents),
  };
}
