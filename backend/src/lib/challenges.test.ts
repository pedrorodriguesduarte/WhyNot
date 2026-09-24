import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { isPlace, pickChallenge, resolvePlace } from "./challenges";

describe("contextual quests", () => {
  it("fits the requested time at a store", () => {
    const challenge = pickChallenge("store", 10);
    assert.equal(challenge.place, "store");
    assert.ok(challenge.estimatedMinutes <= 10);
    assert.ok(["PHOTO", "VIDEO"].includes(challenge.proof));
  });

  it("localizes a store quest to Portuguese", () => {
    const challenge = pickChallenge("store", 5, "pt");
    assert.match(challenge.title, /rótulo|corredores|compraria|itens/i);
    assert.equal(challenge.placeLabel, "Loja");
  });

  it("maps old and new place names", () => {
    assert.equal(resolvePlace("mercado"), "store");
    assert.equal(resolvePlace("home"), "home");
    assert.equal(isPlace("lua"), false);
  });
});
