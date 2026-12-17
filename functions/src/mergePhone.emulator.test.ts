/**
 * Runs against the Firestore and Auth emulators only:
 *   npx firebase emulators:exec --only firestore,auth --project demo-chess \
 *     "node --test lib/mergePhone.emulator.test.js"
 * Without them it is skipped.
 */
import { strict as assert } from "node:assert";
import { test } from "node:test";

import { initializeApp } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import { getFirestore } from "firebase-admin/firestore";

import { mergeOldPhoneAccount } from "./mergePhone";

const live = !!process.env.FIRESTORE_EMULATOR_HOST && !!process.env.FIREBASE_AUTH_EMULATOR_HOST;

test("an old phone account moves into the password account", { skip: !live }, async () => {
  initializeApp({ projectId: "demo-chess" });
  const db = getFirestore();
  const auth = getAuth();

  // Old sign-in: an anonymous account that reserved the number.
  const old = await auth.createUser({});
  const fresh = await auth.createUser({
    email: "998912719555@phone.jschess.app",
    password: "secret1",
    displayName: "Nurmuxammad",
  });
  const friend = "friend1";
  const fan = "fan1";
  await db.doc("phones/998912719555").set({ uid: old.uid });
  await db.doc(`users/${old.uid}`).set({
    displayName: "OldName",
    displayNameLower: "oldname",
    rating: 1450,
    gamesPlayed: 40,
    wins: 25,
    losses: 12,
    draws: 3,
    friendCode: "OLDABC",
    lastRatedGame: "g1",
  });
  await db.doc(`users/${old.uid}/private/progress`).set({
    lessonXp: 320,
    completedLessons: ["l1", "l2"],
    puzzlesSolved: 11,
    puzzleRating: 1330,
    puzzleIndex: 11,
  });
  await db.doc(`users/${old.uid}/friends/${friend}`).set({ name: "Friend", follow: true });
  await db.doc(`users/${friend}`).set({ displayName: "Friend" });
  await db.doc(`users/${fan}`).set({ displayName: "Fan" });
  await db.doc(`users/${fan}/friends/${old.uid}`).set({ name: "OldName", follow: true });
  await db.doc("usernames/oldname").set({ uid: old.uid });
  await db.doc("friendCodes/OLDABC").set({ uid: old.uid });
  await db.doc("games/g1").set({
    players: [old.uid, friend],
    white: old.uid,
    black: friend,
    winner: old.uid,
    status: "finished",
  });
  await db.doc(`friendRequests/${fan}_${old.uid}`).set({ from: fan, to: old.uid });

  // The new password account, just signed up.
  await db.doc(`users/${fresh.uid}`).set({
    displayName: "Nurmuxammad",
    displayNameLower: "nurmuxammad",
    rating: 1200,
    gamesPlayed: 1,
    wins: 1,
    losses: 0,
    draws: 0,
    friendCode: "NEWXYZ",
    lastRatedGame: null,
  });
  await db.doc(`users/${fresh.uid}/private/progress`).set({ lessonXp: 30, completedLessons: ["l3"] });

  assert.equal(await mergeOldPhoneAccount(db, fresh.uid), "merged");

  const me = (await db.doc(`users/${fresh.uid}`).get()).data()!;
  assert.equal(me.displayName, "Nurmuxammad");
  assert.equal(me.rating, 1450);
  assert.equal(me.gamesPlayed, 41);
  assert.equal(me.wins, 26);
  const prog = (await db.doc(`users/${fresh.uid}/private/progress`).get()).data()!;
  assert.equal(prog.lessonXp, 320);
  assert.deepEqual([...prog.completedLessons].sort(), ["l1", "l2", "l3"]);
  assert.ok((await db.doc(`users/${fresh.uid}/friends/${friend}`).get()).exists);
  const fanEntry = await db.doc(`users/${fan}/friends/${fresh.uid}`).get();
  assert.equal(fanEntry.get("name"), "Nurmuxammad");
  assert.equal((await db.doc(`users/${fan}/friends/${old.uid}`).get()).exists, false);
  const g = (await db.doc("games/g1").get()).data()!;
  assert.deepEqual(g.players, [fresh.uid, friend]);
  assert.equal(g.white, fresh.uid);
  assert.equal(g.winner, fresh.uid);
  for (const p of [
    `users/${old.uid}`,
    `users/${old.uid}/private/progress`,
    "phones/998912719555",
    "usernames/oldname",
    "friendCodes/OLDABC",
    `friendRequests/${fan}_${old.uid}`,
  ]) {
    assert.equal((await db.doc(p).get()).exists, false, p);
  }
  await assert.rejects(auth.getUser(old.uid));

  // Signing in again changes nothing.
  assert.equal(await mergeOldPhoneAccount(db, fresh.uid), "no-old-account");
  assert.equal((await db.doc(`users/${fresh.uid}`).get()).get("gamesPlayed"), 41);
});

test("an old account that can still sign in is left alone", { skip: !live }, async () => {
  const db = getFirestore();
  const auth = getAuth();
  const other = await auth.createUser({ email: "someone@gmail.com", password: "secret1" });
  const fresh = await auth.createUser({ email: "998901112233@phone.jschess.app", password: "secret1" });
  await db.doc("phones/998901112233").set({ uid: other.uid });
  await db.doc(`users/${other.uid}`).set({ displayName: "Other", gamesPlayed: 5 });
  assert.equal(await mergeOldPhoneAccount(db, fresh.uid), "old-has-sign-in");
  assert.ok((await db.doc(`users/${other.uid}`).get()).exists);
});
