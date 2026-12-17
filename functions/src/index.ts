/**
 * Cloud Functions for online chess. They only send push notifications;
 * the game itself is checked by firestore.rules.
 *
 * Needs the Blaze (pay-as-you-go) plan. Small apps usually stay inside
 * the free monthly allowance.
 */
import { initializeApp } from "firebase-admin/app";
import { FieldValue, getFirestore } from "firebase-admin/firestore";
import { getMessaging, TokenMessage } from "firebase-admin/messaging";
import { setGlobalOptions } from "firebase-functions/v2";
import { defineString } from "firebase-functions/params";
import {
  onDocumentCreated,
  onDocumentDeleted,
  onDocumentUpdated,
  onDocumentWritten,
} from "firebase-functions/v2/firestore";
import * as logger from "firebase-functions/logger";

import {
  asLocale,
  devicesToNotify,
  feedEntry,
  FriendRequestDoc,
  GameDoc,
  Push,
  pushesForGameUpdate,
  pushesForNewGame,
  pushForFriendAccepted,
  pushForFollow,
  pushForFriendRequest,
} from "./messages";
import { mergeOldPhoneAccount } from "./mergePhone";
import { backfillFollowers, followerRef } from "./followers";

initializeApp();

/**
 * Must match the Firestore database location; scripts/firebase_setup.sh
 * writes it to functions/.env (for example REGION=europe-west1).
 */
const region = defineString("REGION", { default: "us-central1" });

setGlobalOptions({ region, maxInstances: 10 });

const db = getFirestore();

/** Error codes that mean the device token is gone for good. */
const DEAD_TOKEN = new Set([
  "messaging/registration-token-not-registered",
  "messaging/invalid-registration-token",
]);

/** Keeps each push in the player's in-app notification list. */
async function keep(p: Push): Promise<void> {
  const entry = feedEntry(p);
  if (!entry) return;
  try {
    await db
      .collection(`users/${p.uid}/notifications`)
      .add({ ...entry, createdAt: FieldValue.serverTimestamp() });
  } catch (e) {
    logger.warn("Saving a notification failed", { uid: p.uid, e: String(e) });
  }
}

async function send(pushes: Push[]): Promise<void> {
  for (const p of pushes) {
    await keep(p);
    const [all, session] = await Promise.all([
      db.collection(`users/${p.uid}/devices`).get(),
      db.doc(`users/${p.uid}/private/session`).get(),
    ]);
    const targets = devicesToNotify(
      all.docs.map((d) => ({ device: d.get("device") })),
      session.get("device"),
    ).map((i) => all.docs[i]);
    if (targets.length === 0) continue;
    const social = p.type === "friendRequest" || p.type === "friendAccepted";
    const messages: TokenMessage[] = targets.map((d) => {
      const { title, body } = p.text(asLocale(d.get("locale")));
      const data: Record<string, string> = { type: p.type };
      if (p.gameId) data.gameId = p.gameId;
      // A newer "your move" replaces the older one for the same game.
      const tag = p.gameId ? `${p.type === "gameOver" ? "over" : "game"}-${p.gameId}` : undefined;
      return {
        token: d.id,
        notification: { title, body },
        data,
        android: {
          priority: social ? "normal" : "high",
          notification: {
            channelId: social ? "social" : "games",
            tag,
            clickAction: "FLUTTER_NOTIFICATION_CLICK",
          },
        },
        apns: {
          headers: {
            // Delivered at once, as an alert, even on low battery.
            "apns-priority": social ? "5" : "10",
            "apns-push-type": "alert",
            ...(tag ? { "apns-collapse-id": tag } : {}),
          },
          payload: {
            aps: { sound: "default", threadId: p.gameId ?? p.type },
          },
        },
      };
    });
    const res = await getMessaging().sendEach(messages);
    const dead: Promise<unknown>[] = [];
    res.responses.forEach((r, i) => {
      if (r.success) return;
      const code = r.error?.code ?? "";
      if (DEAD_TOKEN.has(code)) {
        dead.push(targets[i].ref.delete());
      } else {
        logger.warn("Push failed", { uid: p.uid, code });
      }
    });
    await Promise.all(dead);
  }
}

export const onGameCreated = onDocumentCreated("games/{gameId}", async (e) => {
  const g = e.data?.data() as GameDoc | undefined;
  if (!g) return;
  await send(pushesForNewGame(e.params.gameId, g));
});

export const onGameUpdated = onDocumentUpdated("games/{gameId}", async (e) => {
  const before = e.data?.before.data() as GameDoc | undefined;
  const after = e.data?.after.data() as GameDoc | undefined;
  if (!before || !after) return;
  await send(pushesForGameUpdate(e.params.gameId, before, after));
});

export const onFriendRequest = onDocumentCreated(
  "friendRequests/{id}",
  async (e) => {
    const r = e.data?.data() as FriendRequestDoc | undefined;
    if (!r) return;
    await send([pushForFriendRequest(r)]);
  },
);

/** A request disappears when answered; it was accepted if they're friends now. */
export const onFriendRequestClosed = onDocumentDeleted(
  "friendRequests/{id}",
  async (e) => {
    const r = e.data?.data() as FriendRequestDoc | undefined;
    if (!r) return;
    const friends = await db.doc(`users/${r.from}/friends/${r.to}`).get();
    if (friends.exists) await send([pushForFriendAccepted(r)]);
  },
);

/** A follow is written by the follower with follow: true; tell the player they follow. */
export const onFollow = onDocumentCreated(
  "users/{uid}/friends/{fid}",
  async (e) => {
    const d = e.data?.data() as
      | { follow?: boolean; moved?: boolean; since?: unknown }
      | undefined;
    if (!d) return;
    const { uid, fid } = e.params;
    const me = await db.doc(`users/${uid}`).get();
    const name = (me.get("displayName") as string | undefined) ?? "";
    // The followed player's list of followers.
    await followerRef(db, fid, uid).set({
      name,
      since: d.since ?? FieldValue.serverTimestamp(),
    });
    // moved: copied from an old phone account, not a new follow.
    if (d.follow !== true || d.moved === true) return;
    await send([pushForFollow(fid, name, uid)]);
  },
);

/** An unfollow takes the player off the other one's followers. */
export const onUnfollow = onDocumentDeleted(
  "users/{uid}/friends/{fid}",
  async (e) => {
    const { uid, fid } = e.params;
    await followerRef(db, fid, uid).delete();
  },
);

/**
 * A sign-in writes the device to users/{uid}/private/session. If the
 * number has an account from the old phone sign-in (before passwords),
 * its rating, games, friends and progress move into this one.
 */
export const onSessionWritten = onDocumentWritten(
  "users/{uid}/private/session",
  async (e) => {
    if (!e.data?.after.exists) return;
    // Follows made before the followers list existed.
    try {
      await backfillFollowers(db, e.params.uid);
    } catch (err) {
      logger.warn("Followers backfill failed", { uid: e.params.uid, err: String(err) });
    }
    const result = await mergeOldPhoneAccount(db, e.params.uid);
    if (result === "merged" || result === "old-has-sign-in") {
      logger.info("Old phone account check", { uid: e.params.uid, result });
    }
  },
);
