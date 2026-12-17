/**
 * Moves an account from the old phone sign-in into the password account
 * for the same number.
 *
 * The old phone sign-in made an anonymous account on the device and
 * reserved the number in phones/{digits}. When that device lost the
 * anonymous account (a reinstall, a new app id or a sign-out), signing
 * up with the number and a password made a second account, and the old
 * rating, games, friends and progress stayed behind on the first one.
 *
 * On each sign-in (the device writes users/{uid}/private/session) this
 * looks for such an old account and, only if it was never given its own
 * sign-in, folds it into the signed-in account and deletes it.
 */
import { getAuth, UserRecord } from "firebase-admin/auth";
import {
  DocumentData,
  DocumentReference,
  FieldValue,
  Firestore,
  Timestamp,
} from "firebase-admin/firestore";
import * as logger from "firebase-functions/logger";

/** Same as kPhoneEmailDomain in lib/core/online/phone_number.dart. */
export const PHONE_EMAIL_DOMAIN = "phone.jschess.app";

/** `998XXXXXXXXX` from a phone account's sign-in email, else null. */
export function phoneFromEmail(email: string | undefined | null): string | null {
  if (!email) return null;
  const e = email.trim().toLowerCase();
  if (!e.endsWith(`@${PHONE_EMAIL_DOMAIN}`)) return null;
  const d = e.substring(0, e.indexOf("@"));
  return /^998[1-9][0-9]{8}$/.test(d) ? d : null;
}

/** True for an account that only ever lived on one device, with no sign-in of its own. */
export function isDeviceOnly(u: UserRecord): boolean {
  return !u.email && !u.phoneNumber && u.providerData.length === 0;
}

export interface Stats {
  rating: number;
  gamesPlayed: number;
  wins: number;
  losses: number;
  draws: number;
  lastRatedGame: string | null;
}

function num(d: DocumentData | undefined, k: string, dflt = 0): number {
  const v = d?.[k];
  return typeof v === "number" && Number.isFinite(v) ? v : dflt;
}

export function statsOf(d: DocumentData | undefined): Stats {
  const g = d?.lastRatedGame;
  return {
    rating: num(d, "rating", 1200),
    gamesPlayed: num(d, "gamesPlayed"),
    wins: num(d, "wins"),
    losses: num(d, "losses"),
    draws: num(d, "draws"),
    lastRatedGame: typeof g === "string" ? g : null,
  };
}

/**
 * Game counts add up. The rating is the one from the account with more
 * games behind it, so a fresh account's 1200 doesn't replace a real one.
 */
export function mergeStats(mine: Stats, old: Stats): Stats {
  const oldLeads = old.gamesPlayed > mine.gamesPlayed;
  return {
    rating: oldLeads ? old.rating : mine.rating,
    gamesPlayed: mine.gamesPlayed + old.gamesPlayed,
    wins: mine.wins + old.wins,
    losses: mine.losses + old.losses,
    draws: mine.draws + old.draws,
    lastRatedGame: mine.lastRatedGame ?? old.lastRatedGame,
  };
}

/** Same rules as ProgressSync on the device: the most of each wins. */
export function mergeProgress(
  mine: DocumentData | undefined,
  old: DocumentData | undefined,
): DocumentData | null {
  if (!old) return null;
  if (!mine) return { ...old };
  const lessons = new Set<string>();
  for (const l of [mine.completedLessons, old.completedLessons]) {
    if (Array.isArray(l)) for (const x of l) if (typeof x === "string") lessons.add(x);
  }
  const oldPuzzles = num(old, "puzzlesSolved") > num(mine, "puzzlesSolved");
  return {
    ...mine,
    lessonXp: Math.max(num(mine, "lessonXp"), num(old, "lessonXp")),
    completedLessons: [...lessons],
    puzzlesSolved: Math.max(num(mine, "puzzlesSolved"), num(old, "puzzlesSolved")),
    puzzleRating: oldPuzzles ? num(old, "puzzleRating", 1201) : num(mine, "puzzleRating", 1201),
    puzzleIndex: Math.max(num(mine, "puzzleIndex"), num(old, "puzzleIndex")),
    updatedAt: FieldValue.serverTimestamp(),
  };
}

/** Fields of a game that name a player. */
const GAME_PLAYER_FIELDS = ["white", "black", "winner", "createdBy", "invitee"];

/** The changes that move a game from [from] to [to], or null if it has none. */
export function gameChanges(g: DocumentData, from: string, to: string): DocumentData | null {
  const out: DocumentData = {};
  if (Array.isArray(g.players) && g.players.includes(from)) {
    out.players = g.players.map((p: unknown) => (p === from ? to : p));
  }
  for (const f of GAME_PLAYER_FIELDS) if (g[f] === from) out[f] = to;
  return Object.keys(out).length ? out : null;
}

/** Writes in batches below Firestore's limit of 500. */
class Writer {
  private batch;
  private n = 0;
  private readonly done: Promise<unknown>[] = [];
  constructor(private readonly db: Firestore) {
    this.batch = db.batch();
  }
  set(ref: DocumentReference, data: DocumentData, merge = false): void {
    this.batch.set(ref, data, { merge });
    this.tick();
  }
  update(ref: DocumentReference, data: DocumentData): void {
    this.batch.update(ref, data);
    this.tick();
  }
  delete(ref: DocumentReference): void {
    this.batch.delete(ref);
    this.tick();
  }
  private tick(): void {
    if (++this.n < 400) return;
    this.done.push(this.batch.commit());
    this.batch = this.db.batch();
    this.n = 0;
  }
  async commit(): Promise<void> {
    if (this.n) this.done.push(this.batch.commit());
    await Promise.all(this.done);
  }
}

export type MergeResult =
  | "merged"
  | "not-phone"
  | "no-old-account"
  | "same-account"
  | "old-has-sign-in"
  | "busy";

/**
 * Folds the old device-only account for [uid]'s number into [uid].
 * Safe to call on every sign-in: it does nothing when there is none.
 */
export async function mergeOldPhoneAccount(db: Firestore, uid: string): Promise<MergeResult> {
  const auth = getAuth();
  let me: UserRecord;
  try {
    me = await auth.getUser(uid);
  } catch {
    return "not-phone";
  }
  const digits = phoneFromEmail(me.email);
  if (!digits) return "not-phone";

  const claimRef = db.doc(`phones/${digits}`);
  const claim = await claimRef.get();
  const oldUid = claim.get("uid");
  if (typeof oldUid !== "string" || !oldUid) return "no-old-account";
  if (oldUid === uid) return "same-account";

  let oldUser: UserRecord | null = null;
  try {
    oldUser = await auth.getUser(oldUid);
  } catch (e) {
    if ((e as { code?: string }).code !== "auth/user-not-found") throw e;
  }
  // Only an account with no way to sign in of its own is moved; anything
  // else belongs to whoever can still sign in to it.
  if (oldUser && !isDeviceOnly(oldUser)) return "old-has-sign-in";

  // Two sign-ins at once must not move the same account twice.
  const mine = await db.runTransaction(async (tx) => {
    const c = await tx.get(claimRef);
    if (c.get("uid") !== oldUid) return false;
    const at = c.get("mergingAt") as Timestamp | undefined;
    if (at && Date.now() - at.toMillis() < 10 * 60 * 1000) return false;
    tx.update(claimRef, { mergingInto: uid, mergingAt: FieldValue.serverTimestamp() });
    return true;
  });
  if (!mine) return "busy";

  const oldRef = db.doc(`users/${oldUid}`);
  const newRef = db.doc(`users/${uid}`);
  const [oldDoc, newDoc] = await Promise.all([oldRef.get(), newRef.get()]);
  if (!oldDoc.exists) {
    await claimRef.delete();
    if (oldUser) await auth.deleteUser(oldUid);
    return "no-old-account";
  }
  const old = oldDoc.data() ?? {};
  const w = new Writer(db);

  // Rating and game counts.
  const stats = mergeStats(statsOf(newDoc.data()), statsOf(old));
  w.set(newRef, stats, true);

  // Lessons and puzzles.
  const [oldProg, newProg] = await Promise.all([
    db.doc(`users/${oldUid}/private/progress`).get(),
    db.doc(`users/${uid}/private/progress`).get(),
  ]);
  const prog = mergeProgress(newProg.data(), oldProg.data());
  if (prog) w.set(db.doc(`users/${uid}/private/progress`), prog);

  // Players the old account follows or is friends with. moved: true keeps
  // onFollow from announcing these as new follows.
  const oldFriends = await db.collection(`users/${oldUid}/friends`).get();
  const mineNow = await db.collection(`users/${uid}/friends`).get();
  const have = new Set(mineNow.docs.map((d) => d.id));
  for (const f of oldFriends.docs) {
    if (f.id === uid || f.id === oldUid || have.has(f.id)) continue;
    w.set(db.doc(`users/${uid}/friends/${f.id}`), { ...f.data(), moved: true });
  }

  // Players who follow the old account, or are its friends: their entry
  // moves to the new account, under its name.
  const newName = (newDoc.get("displayName") as string | undefined) ?? me.displayName ?? "";
  const people = await db.collection("users").listDocuments();
  const others = people.filter((p) => p.id !== uid && p.id !== oldUid);
  for (let i = 0; i < others.length; i += 300) {
    const refs = others.slice(i, i + 300).map((p) => p.collection("friends").doc(oldUid));
    const snaps = refs.length ? await db.getAll(...refs) : [];
    for (const s of snaps) {
      if (!s.exists) continue;
      const theirs = s.ref.parent.parent!;
      const target = theirs.collection("friends").doc(uid);
      w.set(target, { ...s.data(), ...(newName ? { name: newName } : {}), moved: true });
      w.delete(s.ref);
    }
  }

  // Games: the old account's moves, wins and losses become the new one's.
  const games = await db.collection("games").where("players", "array-contains", oldUid).get();
  for (const g of games.docs) {
    const ch = gameChanges(g.data(), oldUid, uid);
    if (ch) w.update(g.ref, ch);
  }
  // Games the old account was invited to but hadn't joined.
  const invites = await db.collection("games").where("invitee", "==", oldUid).get();
  for (const g of invites.docs) {
    if (games.docs.some((x) => x.id === g.id)) continue;
    const ch = gameChanges(g.data(), oldUid, uid);
    if (ch) w.update(g.ref, ch);
  }

  // What the old account leaves behind.
  const [reqFrom, reqTo] = await Promise.all([
    db.collection("friendRequests").where("from", "==", oldUid).get(),
    db.collection("friendRequests").where("to", "==", oldUid).get(),
  ]);
  for (const r of [...reqFrom.docs, ...reqTo.docs]) w.delete(r.ref);
  w.delete(db.doc(`queue/${oldUid}`));
  const oldName = old.displayNameLower;
  if (typeof oldName === "string" && oldName) {
    const n = await db.doc(`usernames/${oldName}`).get();
    if (n.get("uid") === oldUid) w.delete(n.ref);
  }
  const oldCode = old.friendCode;
  if (typeof oldCode === "string" && oldCode) {
    const c = await db.doc(`friendCodes/${oldCode}`).get();
    if (c.get("uid") === oldUid) w.delete(c.ref);
  }
  // The number's sign-in email already keeps it to one account.
  w.delete(claimRef);
  await w.commit();

  await db.recursiveDelete(oldRef);
  if (oldUser) await auth.deleteUser(oldUid);

  logger.info("Moved an old phone account into its password account", {
    uid,
    oldUid,
    games: games.size,
    friends: oldFriends.size,
  });
  return "merged";
}
