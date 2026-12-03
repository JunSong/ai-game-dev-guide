import test from "node:test";
import assert from "node:assert/strict";
import { TOTAL_STARS, canFinish, collectStar, horizontalVelocity } from "../src/gameLogic.js";

test("collectStar never exceeds the configured total", () => {
  assert.equal(collectStar(0), 1);
  assert.equal(collectStar(TOTAL_STARS), TOTAL_STARS);
});

test("the goal unlocks only after every star is collected", () => {
  assert.equal(canFinish(4), false);
  assert.equal(canFinish(5), true);
});

test("horizontal input resolves to one deterministic velocity", () => {
  assert.equal(horizontalVelocity({ left: true, right: false }), -230);
  assert.equal(horizontalVelocity({ left: false, right: true }), 230);
  assert.equal(horizontalVelocity({ left: true, right: true }), 0);
});
