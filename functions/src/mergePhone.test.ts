import { strict as assert } from "node:assert";
import { test } from "node:test";

import {
  gameChanges,
  mergeProgress,
  mergeStats,
  phoneFromEmail,
  statsOf,
} from "./mergePhone";

test("reads the number from a phone account's sign-in email", () => {
  assert.equal(phoneFromEmail("998912719555@phone.jschess.app"), "998912719555");
  assert.equal(phoneFromEmail(" 998912719555@PHONE.jschess.app "), "998912719555");
  assert.equal(phoneFromEmail("998012719555@phone.jschess.app"), null);
  assert.equal(phoneFromEmail("99891271955@phone.jschess.app"), null);
  assert.equal(phoneFromEmail("someone@gmail.com"), null);
  assert.equal(phoneFromEmail(undefined), null);
});

test("game counts add up and the rating with more games behind it stays", () => {
  const fresh = statsOf({ rating: 1200, gamesPlayed: 2, wins: 1, losses: 1, draws: 0 });
  const old = statsOf({
    rating: 1420,
    gamesPlayed: 30,
    wins: 18,
    losses: 9,
    draws: 3,
    lastRatedGame: "g30",
  });
  const m = mergeStats(fresh, old);
  assert.equal(m.rating, 1420);
  assert.equal(m.gamesPlayed, 32);
  assert.equal(m.wins, 19);
  assert.equal(m.losses, 10);
  assert.equal(m.draws, 3);
  assert.equal(m.lastRatedGame, "g30");
  // The other way round, the newer account's rating stays.
  assert.equal(mergeStats(old, fresh).rating, 1420);
  assert.equal(mergeStats(statsOf({ rating: 1300, gamesPlayed: 5 }), statsOf({ rating: 1100, gamesPlayed: 1 })).rating, 1300);
});

test("missing stats count as a new player's", () => {
  assert.deepEqual(statsOf(undefined), {
    rating: 1200,
    gamesPlayed: 0,
    wins: 0,
    losses: 0,
    draws: 0,
    lastRatedGame: null,
  });
});

test("progress keeps the most of each, like the app does", () => {
  const m = mergeProgress(
    { lessonXp: 40, completedLessons: ["a"], puzzlesSolved: 2, puzzleRating: 1210, puzzleIndex: 2 },
    { lessonXp: 300, completedLessons: ["a", "b"], puzzlesSolved: 9, puzzleRating: 1340, puzzleIndex: 9 },
  )!;
  assert.equal(m.lessonXp, 300);
  assert.deepEqual([...m.completedLessons].sort(), ["a", "b"]);
  assert.equal(m.puzzlesSolved, 9);
  assert.equal(m.puzzleRating, 1340);
  assert.equal(m.puzzleIndex, 9);
  assert.equal(mergeProgress({ lessonXp: 1 }, undefined), null);
  assert.equal(mergeProgress(undefined, { lessonXp: 5 })!.lessonXp, 5);
});

test("a game moves every mention of the old account", () => {
  const ch = gameChanges(
    { players: ["old", "bob"], white: "old", black: "bob", winner: "old", createdBy: "bob", invitee: "old" },
    "old",
    "new",
  )!;
  assert.deepEqual(ch.players, ["new", "bob"]);
  assert.equal(ch.white, "new");
  assert.equal(ch.winner, "new");
  assert.equal(ch.invitee, "new");
  assert.equal(ch.createdBy, undefined);
  assert.equal(gameChanges({ players: ["a", "b"], white: "a" }, "old", "new"), null);
});
