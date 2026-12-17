/**
 * users/{uid}/followers/{fid}: the players who follow uid, kept by the
 * server from each player's own users/{fid}/friends/{uid} entry, so a
 * player can see who follows them. Players can only read their own list.
 */
import { DocumentReference, FieldValue, Firestore } from "firebase-admin/firestore";

export function followerRef(db: Firestore, uid: string, fid: string): DocumentReference {
  return db.doc(`users/${uid}/followers/${fid}`);
}

/**
 * Builds [uid]'s followers from follows made before this list existed.
 * Runs once per player; the marker sits in users/{uid}/private/followers.
 */
export async function backfillFollowers(db: Firestore, uid: string): Promise<number> {
  const marker = db.doc(`users/${uid}/private/followers`);
  if ((await marker.get()).get("ready") === true) return 0;
  const people = (await db.collection("users").listDocuments()).filter((p) => p.id !== uid);
  let found = 0;
  for (let i = 0; i < people.length; i += 300) {
    const refs = people.slice(i, i + 300).map((p) => p.collection("friends").doc(uid));
    const snaps = refs.length ? await db.getAll(...refs) : [];
    const followers = snaps.filter((s) => s.exists);
    if (followers.length === 0) continue;
    const names = await db.getAll(...followers.map((s) => s.ref.parent.parent!));
    const batch = db.batch();
    followers.forEach((s, j) => {
      const fid = s.ref.parent.parent!.id;
      batch.set(followerRef(db, uid, fid), {
        name: (names[j].get("displayName") as string | undefined) ?? "",
        since: s.get("since") ?? FieldValue.serverTimestamp(),
      });
    });
    await batch.commit();
    found += followers.length;
  }
  await marker.set({ ready: true, at: FieldValue.serverTimestamp() });
  return found;
}
