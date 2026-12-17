import { test } from "node:test";
import assert from "node:assert/strict";

import {
  devicesToNotify,
  feedEntry,
  GameDoc,
  pushesForGameUpdate,
  pushesForNewGame,
  pushForFriendAccepted,
  pushForFollow,
  pushForFriendRequest,
} from "./messages";

const base: GameDoc = {
  white: "w",
  black: "b",
  whiteName: "Ali",
  blackName: "Vali",
  status: "active",
  createdBy: "w",
  invitee: null,
  tcKey: "5+0",
  moves: [],
  drawOffer: null,
  winner: null,
  reason: null,
};

test("a challenge notifies the invitee", () => {
  const p = pushesForNewGame("g1", { ...base, status: "pending", invitee: "b" });
  assert.equal(p.length, 1);
  assert.equal(p[0].uid, "b");
  assert.equal(p[0].type, "invite");
  assert.match(p[0].text("uz").body, /Ali/);
  assert.equal(pushesForNewGame("g1", base).length, 0);
});

test("a move notifies the side to move", () => {
  const p = pushesForGameUpdate("g1", base, { ...base, moves: ["e2e4"] });
  assert.equal(p.length, 1);
  assert.equal(p[0].uid, "b");
  assert.equal(p[0].type, "turn");
  assert.equal(p[0].text("en").title, "Your move");
  const p2 = pushesForGameUpdate(
    "g1",
    { ...base, moves: ["e2e4"] },
    { ...base, moves: ["e2e4", "e7e5"] },
  );
  assert.equal(p2[0].uid, "w");
});

test("the end of a game notifies both players with their own result", () => {
  const p = pushesForGameUpdate("g1", base, {
    ...base,
    status: "finished",
    winner: "w",
    reason: "resignation",
  });
  assert.deepEqual(p.map((x) => x.uid), ["w", "b"]);
  assert.equal(p[0].text("en").title, "You won!");
  assert.equal(p[1].text("en").title, "You lost");
  assert.match(p[1].text("ru").body, /Ali/);
});

test("answered challenges notify the sender", () => {
  const pending = { ...base, status: "pending", invitee: "b" };
  const accepted = pushesForGameUpdate("g1", pending, { ...pending, status: "active" });
  assert.equal(accepted[0].uid, "w");
  const declined = pushesForGameUpdate("g1", pending, { ...pending, status: "declined" });
  assert.equal(declined[0].type, "gameOver");
});

test("a draw offer notifies the opponent", () => {
  const p = pushesForGameUpdate("g1", base, { ...base, drawOffer: "b" });
  assert.equal(p[0].uid, "w");
});

test("aborts and clock-only changes send nothing", () => {
  assert.equal(pushesForGameUpdate("g1", base, { ...base, status: "aborted" }).length, 0);
  assert.equal(pushesForGameUpdate("g1", base, { ...base }).length, 0);
});

test("friend requests", () => {
  const r = { from: "a", to: "b", fromName: "Ali", toName: "Vali" };
  assert.equal(pushForFriendRequest(r).uid, "b");
  assert.equal(pushForFriendAccepted(r).uid, "a");
  assert.match(pushForFriendAccepted(r).text("uz").body, /Vali/);
});

test("pushes go to the device the account is signed in on", () => {
  const devices = [{ device: "old" }, { device: "new" }, {}];
  assert.deepEqual(devicesToNotify(devices, "new"), [1]);
  // Not saved yet from the new device: only tokens from older app versions.
  assert.deepEqual(devicesToNotify(devices, "other"), [2]);
  // No session written yet: every device, as before.
  assert.deepEqual(devicesToNotify(devices, undefined), [0, 1, 2]);
});

test("a follow tells the followed player who it was", () => {
  const p = pushForFollow("b", "Vali");
  assert.equal(p.uid, "b");
  assert.equal(p.type, "friendRequest");
  assert.match(p.text("uz").body, /Vali/);
  assert.match(pushForFollow("b", "").text("en").body, /\?/);
});

test("pushes are kept for the in-app list, except single moves", () => {
  const invite = pushesForNewGame("g1", { ...base, status: "pending", invitee: "b" })[0];
  const e = feedEntry(invite)!;
  assert.equal(e.type, "invite");
  assert.equal(e.gameId, "g1");
  assert.equal(e.from, "w");
  assert.equal(e.read, false);
  const text = e.text as Record<string, { title: string; body: string }>;
  assert.equal(text.uz.title, "Yangi chaqiruv");
  assert.equal(text.en.title, "New challenge");
  assert.ok(text.ru.body.includes("Ali"));

  const move = pushesForGameUpdate("g1", base, { ...base, moves: ["e2e4"] })[0];
  assert.equal(feedEntry(move), null);

  const follow = feedEntry(pushForFollow("b", "Ali", "w"))!;
  assert.equal(follow.type, "follow");
  assert.equal(follow.from, "w");
  assert.equal(feedEntry(pushForFriendRequest({ from: "w", to: "b", fromName: "Ali" }))!.from, "w");
});
