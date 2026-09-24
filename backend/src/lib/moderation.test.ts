import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { reviewMissionText } from "./moderation";

describe("moderação", () => {
  it("permite uma missão comum", () => {
    const result = reviewMissionText(["Faça 20 flexões em um parque e fotografe o lugar."]);
    assert.equal(result.ok, true);
  });

  it("bloqueia invasão e violência", () => {
    const result = reviewMissionText(["Invada um prédio abandonado com uma pistola."]);
    assert.equal(result.ok, false);
  });
});
