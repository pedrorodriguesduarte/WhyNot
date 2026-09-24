import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { progressFromTotalXp, xpRequiredForLevel } from "./xp";

describe("xp", () => {
  it("começa no nível 1", () => {
    const progress = progressFromTotalXp(0, 400, 100);
    assert.equal(progress.level, 1);
    assert.equal(progress.xpIntoLevel, 0);
    assert.equal(progress.xpForNextLevel, 400);
  });

  it("sobe de nível ao completar a barra", () => {
    const progress = progressFromTotalXp(400, 400, 100);
    assert.equal(progress.level, 2);
    assert.equal(progress.xpIntoLevel, 0);
    assert.equal(progress.xpForNextLevel, 500);
  });

  it("mostra o progresso dentro do nível", () => {
    const progress = progressFromTotalXp(550, 400, 100);
    assert.equal(progress.level, 2);
    assert.equal(progress.xpIntoLevel, 150);
    assert.equal(progress.xpForNextLevel, 500);
  });

  it("pede 1500 XP no nível 12 com a configuração padrão", () => {
    assert.equal(xpRequiredForLevel(12, 400, 100), 1500);
  });
});
