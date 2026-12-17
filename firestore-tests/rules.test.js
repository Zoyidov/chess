// Checks firestore.rules against the same writes the app makes
// (lib/core/online/firebase_online_service.dart and online_game_logic.dart).
// Run with: npm test   (starts the Firestore emulator; needs Java)
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import firebase from 'firebase/compat/app';
import 'firebase/compat/firestore';

const ts = () => firebase.firestore.FieldValue.serverTimestamp();
const Timestamp = firebase.firestore.Timestamp;

let env;

before(async () => {
  const [host, port] = (process.env.FIRESTORE_EMULATOR_HOST ?? '127.0.0.1:8080').split(':');
  env = await initializeTestEnvironment({
    projectId: 'demo-chess',
    firestore: {
      rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8'),
      host,
      port: Number(port),
    },
  });
});

after(async () => env?.cleanup());
beforeEach(async () => env.clearFirestore());

const db = (uid) => env.authenticatedContext(uid).firestore();

// ---------------------------------------------------------------- helpers

function deltas(r, o) {
  const e = 1 / (1 + Math.pow(10, (o - r) / 400));
  return {
    win: Math.round(32 * (1 - e)),
    draw: Math.round(32 * (0.5 - e)),
    loss: Math.round(32 * (0 - e)),
  };
}

const CODES = { alice: 'ABCDE2', bob: 'BCDEF3', carol: 'CDEFG4' };

function profile(uid, rating = 1200) {
  return {
    displayName: uid,
    displayNameLower: uid,
    rating,
    gamesPlayed: 0,
    wins: 0,
    losses: 0,
    draws: 0,
    friendCode: CODES[uid],
    photoUrl: null,
    lastSeen: Timestamp.now(),
    createdAt: Timestamp.now(),
    lastRatedGame: null,
  };
}

/** Sets up documents without checking rules. */
async function seed(fn) {
  await env.withSecurityRulesDisabled(async (ctx) => fn(ctx.firestore()));
}

async function seedUsers(...uids) {
  await seed(async (f) => {
    for (const u of uids) {
      await f.doc(`users/${u}`).set(profile(u, u === 'bob' ? 1300 : 1200));
      await f.doc(`friendCodes/${CODES[u]}`).set({ uid: u });
    }
  });
}

function newGame({ white, black, wr = 1200, br = 1300, createdBy, invitee = null, rated = true }) {
  return {
    white,
    black,
    players: [white, black],
    whiteName: white,
    blackName: black,
    whiteRating: wr,
    blackRating: br,
    baseMs: 300000,
    incMs: 0,
    tcKey: '5+0',
    status: invitee ? 'pending' : 'active',
    createdBy,
    invitee,
    moves: [],
    whiteMs: 300000,
    blackMs: 300000,
    lastMoveAt: ts(),
    drawOffer: null,
    result: null,
    reason: null,
    winner: null,
    rated,
    deltas: { white: deltas(wr, br), black: deltas(br, wr) },
    ratingDone: { white: false, black: false },
    createdAt: ts(),
    finishedAt: null,
  };
}

/** An active game seeded directly, e.g. with old timestamps. */
async function seedGame(id, extra = {}) {
  const g = newGame({ white: 'alice', black: 'bob', createdBy: 'alice' });
  await seed((f) =>
    f.doc(`games/${id}`).set({
      ...g,
      lastMoveAt: Timestamp.now(),
      createdAt: Timestamp.now(),
      ...extra,
    }),
  );
}

async function makeFriends(a, b) {
  await seed(async (f) => {
    await f.doc(`users/${a}/friends/${b}`).set({ name: b, since: Timestamp.now() });
    await f.doc(`users/${b}/friends/${a}`).set({ name: a, since: Timestamp.now() });
  });
}

// ------------------------------------------------------------------ tests

describe('profiles', () => {
  test('a new player reserves a friend code and creates a profile', async () => {
    const f = db('alice');
    const b = f.batch();
    b.set(f.doc('friendCodes/ABCDE2'), { uid: 'alice' });
    b.set(f.doc('usernames/alice'), { uid: 'alice' });
    b.set(f.doc('users/alice'), { ...profile('alice'), lastSeen: ts(), createdAt: ts() });
    await assertSucceeds(b.commit());
  });

  test('a profile needs its name, and a name has one owner', async () => {
    const f = db('alice');
    // No name claimed with it.
    const b1 = f.batch();
    b1.set(f.doc('friendCodes/ABCDE2'), { uid: 'alice' });
    b1.set(f.doc('users/alice'), { ...profile('alice'), lastSeen: ts(), createdAt: ts() });
    await assertFails(b1.commit());
    // Bob already uses "alice".
    await seed((x) => x.doc('usernames/alice').set({ uid: 'bob' }));
    const b2 = f.batch();
    b2.set(f.doc('friendCodes/ABCDE2'), { uid: 'alice' });
    b2.set(f.doc('usernames/alice'), { uid: 'alice' });
    b2.set(f.doc('users/alice'), { ...profile('alice'), lastSeen: ts(), createdAt: ts() });
    await assertFails(b2.commit());
    // Anyone can see whether a name is free; nobody frees someone else's.
    await assertSucceeds(env.unauthenticatedContext().firestore().doc('usernames/alice').get());
    await assertFails(f.doc('usernames/alice').delete());
    // A name can't be claimed apart from a profile that uses it.
    await assertFails(f.doc('usernames/zed').set({ uid: 'alice' }));
  });

  test("can't start with a higher rating or someone else's code", async () => {
    await seed((x) => x.doc('friendCodes/BCDEF3').set({ uid: 'bob' }));
    const f = db('alice');
    const b = f.batch();
    b.set(f.doc('friendCodes/ABCDE2'), { uid: 'alice' });
    b.set(f.doc('users/alice'), { ...profile('alice'), rating: 2000, lastSeen: ts(), createdAt: ts() });
    await assertFails(b.commit());
    await assertFails(
      f.doc('users/alice').set({ ...profile('alice'), friendCode: 'BCDEF3', lastSeen: ts(), createdAt: ts() }),
    );
  });

  test('name and presence can change, rating cannot', async () => {
    await seedUsers('alice');
    const f = db('alice');
    // A new name is claimed and the old one freed in the same write.
    const rename = f.batch();
    rename.update(f.doc('users/alice'), { displayName: 'Alisa', displayNameLower: 'alisa' });
    rename.set(f.doc('usernames/alisa'), { uid: 'alice' });
    await assertSucceeds(rename.commit());
    await assertFails(f.doc('users/alice').update({ displayName: 'Zara', displayNameLower: 'zara' }));
    await seed((x) => x.doc('usernames/bobby').set({ uid: 'bob' }));
    const steal = f.batch();
    steal.update(f.doc('users/alice'), { displayName: 'Bobby', displayNameLower: 'bobby' });
    steal.set(f.doc('usernames/bobby'), { uid: 'alice' });
    await assertFails(steal.commit());
    // Only the case changes: still the same name.
    await assertSucceeds(f.doc('users/alice').update({ displayName: 'ALISA', displayNameLower: 'alisa' }));
    await assertSucceeds(f.doc('usernames/alisa').delete());
    await assertSucceeds(f.doc('users/alice').update({ lastSeen: ts() }));
    await assertFails(f.doc('users/alice').update({ rating: 3000 }));
    await assertFails(db('bob').doc('users/alice').update({ lastSeen: ts() }));
  });

  test('private progress and devices are only for the owner', async () => {
    await seedUsers('alice');
    await assertSucceeds(db('alice').doc('users/alice/private/progress').set({ lessonXp: 10 }));
    await assertFails(db('bob').doc('users/alice/private/progress').get());
    await assertSucceeds(
      db('alice').doc('users/alice/devices/tok1').set({
        token: 'tok1', platform: 'android', locale: 'uz', updatedAt: ts(),
        device: 'phone1',
      }),
    );
    await assertFails(db('bob').doc('users/alice/devices/tok1').get());
    // The one device the account is signed in on.
    await assertSucceeds(
      db('alice').doc('users/alice/private/session').set({
        device: 'phone1', platform: 'android', at: ts(),
      }),
    );
    await assertFails(db('bob').doc('users/alice/private/session').get());
    await assertFails(
      db('bob').doc('users/alice/private/session').set({ device: 'x' }),
    );
  });
});

describe('best move help', () => {
  async function challenge(extra, ready) {
    await seedUsers('alice', 'bob');
    await makeFriends('alice', 'bob');
    for (const u of ready) {
      await assertSucceeds(db(u).doc(`users/${u}`).update({ lastSeen: ts(), helpReady: true }));
    }
    const g = newGame({ white: 'alice', black: 'bob', createdBy: 'alice' });
    return db('alice').doc('games/h1').set({
      ...g, status: 'pending', invitee: 'bob', rated: true, ...extra,
    });
  }

  test('a rated game may have it, whatever version the players have', async () => {
    await assertSucceeds(challenge({ help: true }, []));
    // Nobody can switch it off or on later.
    await assertSucceeds(
      db('bob').doc('games/h1').update({ status: 'active', lastMoveAt: ts() }),
    );
    await assertFails(db('alice').doc('games/h1').update({ help: false }));
  });

  test('never in a casual game', async () => {
    await assertFails(challenge({ help: true, rated: false }, ['alice', 'bob']));
    await assertSucceeds(challenge({}, ['alice']));
    await assertFails(db('bob').doc('users/alice').update({ helpReady: true }));
  });
});

describe('friends', () => {
  test('request, accept, remove', async () => {
    await seedUsers('alice', 'bob');
    await assertSucceeds(
      db('alice').doc('friendRequests/alice_bob').set({
        from: 'alice', to: 'bob', fromName: 'alice', toName: 'bob', createdAt: ts(),
      }),
    );
    // Bob sees it through the app's query.
    await assertSucceeds(db('bob').collection('friendRequests').where('to', '==', 'bob').get());
    await assertFails(db('carol').doc('friendRequests/alice_bob').get());
    // Looking for a request that may not exist has to be a query.
    await assertFails(db('alice').doc('friendRequests/bob_alice').get());
    await assertSucceeds(
      db('alice').collection('friendRequests')
        .where('to', '==', 'alice').where('from', '==', 'bob').limit(1).get(),
    );

    const f = db('bob');
    const b = f.batch();
    b.set(f.doc('users/bob/friends/alice'), { name: 'alice', since: ts() });
    b.set(f.doc('users/alice/friends/bob'), { name: 'bob', since: ts() });
    b.delete(f.doc('friendRequests/alice_bob'));
    await assertSucceeds(b.commit());

    const fa = db('alice');
    const r = fa.batch();
    r.delete(fa.doc('users/alice/friends/bob'));
    r.delete(fa.doc('users/bob/friends/alice'));
    await assertSucceeds(r.commit());
  });

  test("can't add yourself to someone's friends without their request", async () => {
    await seedUsers('alice', 'bob');
    await assertFails(db('alice').doc('users/bob/friends/alice').set({ name: 'alice', since: ts() }));
    await assertFails(
      db('alice').doc('friendRequests/bob_alice').set({
        from: 'bob', to: 'alice', fromName: 'bob', toName: 'alice', createdAt: ts(),
      }),
    );
  });
});

describe('follows', () => {
  test('anyone can follow a player in one step, and unfollow', async () => {
    await seedUsers('alice', 'bob');
    const f = db('alice');
    await assertSucceeds(
      f.doc('users/alice/friends/bob').set({ name: 'bob', since: ts(), follow: true }),
    );
    await assertSucceeds(f.doc('users/alice/friends/bob').delete());
  });

  test("a follow is only for my own list, of a real player who isn't me", async () => {
    await seedUsers('alice', 'bob');
    const f = db('alice');
    await assertFails(
      f.doc('users/bob/friends/alice').set({ name: 'alice', since: ts(), follow: true }),
    );
    await assertFails(
      f.doc('users/alice/friends/alice').set({ name: 'alice', since: ts(), follow: true }),
    );
    await assertFails(
      f.doc('users/alice/friends/ghost').set({ name: 'ghost', since: ts(), follow: true }),
    );
    // Without follow: true it is still a friendship, which needs a request.
    await assertFails(f.doc('users/alice/friends/bob').set({ name: 'bob', since: ts() }));
  });
});

describe('followers and notifications', () => {
  test('only I can read who follows me, and only the server writes it', async () => {
    await seedUsers('alice', 'bob');
    await seed((f) => f.doc('users/bob/followers/alice').set({ name: 'alice', since: Timestamp.now() }));
    await assertSucceeds(db('bob').doc('users/bob/followers/alice').get());
    await assertSucceeds(db('bob').collection('users/bob/followers').get());
    await assertFails(db('alice').doc('users/bob/followers/alice').get());
    await assertFails(
      db('alice').doc('users/bob/followers/alice').set({ name: 'alice', since: ts() }),
    );
    await assertFails(db('bob').doc('users/bob/followers/carol').set({ name: 'x', since: ts() }));
    await assertFails(db('bob').doc('users/bob/followers/alice').delete());
  });

  test('my notifications: read, mark read, clear; nothing else', async () => {
    await seedUsers('alice', 'bob');
    await seed((f) =>
      f.doc('users/bob/notifications/n1').set({ type: 'follow', read: false, text: {} }),
    );
    const bob = db('bob');
    await assertSucceeds(bob.collection('users/bob/notifications').get());
    await assertFails(db('alice').collection('users/bob/notifications').get());
    await assertFails(bob.doc('users/bob/notifications/n1').update({ type: 'invite' }));
    await assertFails(bob.doc('users/bob/notifications/n1').update({ read: false }));
    await assertFails(bob.doc('users/bob/notifications/n2').set({ type: 'x', read: true }));
    await assertFails(db('alice').doc('users/bob/notifications/n1').update({ read: true }));
    await assertSucceeds(bob.doc('users/bob/notifications/n1').update({ read: true }));
    await assertFails(db('alice').doc('users/bob/notifications/n1').delete());
    await assertSucceeds(bob.doc('users/bob/notifications/n1').delete());
  });
});

describe('matchmaking', () => {
  test('a waiting player is taken into a new game', async () => {
    await seedUsers('alice', 'bob');
    await assertSucceeds(
      db('bob').doc('queue/bob').set({
        uid: 'bob', name: 'bob', rating: 1300, tcKey: '5+0', open: true,
        gameId: null, heartbeat: ts(), createdAt: ts(),
      }),
    );
    await assertSucceeds(
      db('alice').collection('queue').where('tcKey', '==', '5+0').where('open', '==', true).get(),
    );
    const f = db('alice');
    await assertSucceeds(
      f.runTransaction(async (tx) => {
        tx.set(f.doc('games/m1'), newGame({ white: 'alice', black: 'bob', createdBy: 'alice' }));
        tx.update(f.doc('queue/bob'), { open: false, gameId: 'm1' });
      }),
    );
    await assertSucceeds(db('bob').doc('games/m1').get());
    await assertFails(db('carol').doc('games/m1').get());
  });

  test("can't create a rated game against someone who isn't waiting", async () => {
    await seedUsers('alice', 'bob');
    await assertFails(
      db('alice').doc('games/m2').set(newGame({ white: 'alice', black: 'bob', createdBy: 'alice' })),
    );
  });

  test('wrong ratings or rating deltas are refused', async () => {
    await seedUsers('alice', 'bob');
    await seed((f) =>
      f.doc('queue/bob').set({
        uid: 'bob', name: 'bob', rating: 1300, tcKey: '5+0', open: true,
        gameId: null, heartbeat: Timestamp.now(), createdAt: Timestamp.now(),
      }),
    );
    const f = db('alice');
    const g = newGame({ white: 'alice', black: 'bob', createdBy: 'alice' });
    await assertFails(
      f.runTransaction(async (tx) => {
        tx.set(f.doc('games/m3'), { ...g, deltas: { ...g.deltas, white: { win: 40, draw: 20, loss: 0 } } });
        tx.update(f.doc('queue/bob'), { open: false, gameId: 'm3' });
      }),
    );
    await assertFails(
      f.runTransaction(async (tx) => {
        tx.set(f.doc('games/m3'), { ...g, blackRating: 900 });
        tx.update(f.doc('queue/bob'), { open: false, gameId: 'm3' });
      }),
    );
  });
});

describe('challenges', () => {
  test('a friend can be challenged; they accept or decline', async () => {
    await seedUsers('alice', 'bob');
    await makeFriends('alice', 'bob');
    const g = newGame({ white: 'alice', black: 'bob', createdBy: 'alice', invitee: 'bob', rated: false });
    await assertSucceeds(db('alice').doc('games/c1').set(g));
    await assertFails(db('alice').doc('games/c1').update({ status: 'active', lastMoveAt: ts() }));
    await assertSucceeds(db('bob').doc('games/c1').update({ status: 'active', lastMoveAt: ts() }));

    await assertSucceeds(db('alice').doc('games/c2').set(g));
    await assertSucceeds(db('bob').doc('games/c2').update({ status: 'declined', finishedAt: ts() }));

    await assertSucceeds(db('alice').doc('games/c3').set(g));
    await assertSucceeds(
      db('alice').doc('games/c3').update({ status: 'aborted', drawOffer: null, finishedAt: ts() }),
    );
  });

  test('either side of a follow can challenge the other', async () => {
    await seedUsers('alice', 'bob', 'carol');
    await seed((f) =>
      f.doc('users/alice/friends/bob').set({ name: 'bob', since: Timestamp.now(), follow: true }),
    );
    // Alice follows Bob, so Alice can challenge Bob...
    await assertSucceeds(
      db('alice').doc('games/f1').set(
        newGame({ white: 'alice', black: 'bob', createdBy: 'alice', invitee: 'bob', rated: false }),
      ),
    );
    // ...and Bob can challenge Alice back.
    await assertSucceeds(
      db('bob').doc('games/f2').set(
        newGame({ white: 'alice', black: 'bob', createdBy: 'bob', invitee: 'alice', rated: false }),
      ),
    );
  });

  test("strangers can't be challenged", async () => {
    await seedUsers('alice', 'carol');
    await assertFails(
      db('alice').doc('games/c4').set(
        newGame({ white: 'alice', black: 'carol', br: 1200, createdBy: 'alice', invitee: 'carol' }),
      ),
    );
  });
});

describe('game codes', () => {
  const room = (uid) => ({
    uid, name: uid, tcKey: '5+0', baseMs: 300000, incMs: 0, open: true,
    gameId: null, createdAt: ts(),
  });

  test('a friend joins a game by its short code', async () => {
    await seedUsers('alice', 'bob');
    await assertSucceeds(db('bob').doc('rooms/K7QD').set(room('bob')));
    await assertSucceeds(db('alice').doc('rooms/K7QD').get());
    const f = db('alice');
    await assertSucceeds(
      f.runTransaction(async (tx) => {
        tx.set(f.doc('games/r1'), {
          ...newGame({ white: 'alice', black: 'bob', createdBy: 'alice', rated: false }),
          room: 'K7QD',
        });
        tx.update(f.doc('rooms/K7QD'), { open: false, gameId: 'r1' });
      }),
    );
    await assertSucceeds(db('bob').doc('games/r1').get());
    await assertFails(db('alice').doc('rooms/K7QD').delete());
    await assertSucceeds(db('bob').doc('rooms/K7QD').delete());
  });

  test('codes are short, owned and joined only once', async () => {
    await seedUsers('alice', 'bob', 'carol');
    await assertFails(db('bob').doc('rooms/K7QDX2').set(room('bob')));
    await assertFails(db('bob').doc('rooms/K7Q0').set(room('bob')));
    await assertFails(db('bob').doc('rooms/K7QD').set(room('alice')));
    await assertSucceeds(db('bob').doc('rooms/K7QD').set(room('bob')));
    // Someone else can't take over a fresh code.
    await assertFails(db('carol').doc('rooms/K7QD').set(room('carol')));
    // A rated game, or a game without the room, is refused.
    const f = db('alice');
    await assertFails(
      f.runTransaction(async (tx) => {
        tx.set(f.doc('games/r2'), {
          ...newGame({ white: 'alice', black: 'bob', createdBy: 'alice', rated: true }),
          room: 'K7QD',
        });
        tx.update(f.doc('rooms/K7QD'), { open: false, gameId: 'r2' });
      }),
    );
    await assertFails(
      db('alice').doc('rooms/K7QD').update({ open: false, gameId: 'nothing' }),
    );
    await assertSucceeds(
      f.runTransaction(async (tx) => {
        tx.set(f.doc('games/r3'), {
          ...newGame({ white: 'alice', black: 'bob', createdBy: 'alice', rated: false }),
          room: 'K7QD',
        });
        tx.update(f.doc('rooms/K7QD'), { open: false, gameId: 'r3' });
      }),
    );
    // Closed now: carol can't join too.
    const c = db('carol');
    await assertFails(
      c.runTransaction(async (tx) => {
        tx.set(c.doc('games/r4'), {
          ...newGame({ white: 'carol', black: 'bob', createdBy: 'carol', rated: false }),
          room: 'K7QD',
        });
        tx.update(c.doc('rooms/K7QD'), { open: false, gameId: 'r4' });
      }),
    );
  });

  test('a room opened as rated gives a rated game', async () => {
    await seedUsers('alice', 'bob');
    await assertSucceeds(db('bob').doc('rooms/K7QD').set({ ...room('bob'), rated: true }));
    const f = db('alice');
    await assertSucceeds(
      f.runTransaction(async (tx) => {
        tx.set(f.doc('games/r5'), {
          ...newGame({ white: 'alice', black: 'bob', createdBy: 'alice', rated: true }),
          room: 'K7QD',
        });
        tx.update(f.doc('rooms/K7QD'), { open: false, gameId: 'r5' });
      }),
    );
    await assertFails(db('bob').doc('rooms/K7QE').set({ ...room('bob'), rated: 'yes' }));
    await assertFails(
      db('alice').doc('games/r6').set({
        ...newGame({ white: 'alice', black: 'bob', createdBy: 'alice', rated: true }),
        room: 'K7QD',
      }),
    );
  });

  test('an hour-old code can be reused by someone else', async () => {
    await seedUsers('bob', 'carol');
    await seed((f) =>
      f.doc('rooms/K7QD').set({
        ...room('bob'),
        createdAt: Timestamp.fromMillis(Date.now() - 2 * 3600 * 1000),
      }),
    );
    await assertSucceeds(db('carol').doc('rooms/K7QD').set(room('carol')));
  });
});

describe('moves and clocks', () => {
  test('players alternate; only the side to move can move', async () => {
    await seedUsers('alice', 'bob');
    await seedGame('g1');
    const a = db('alice').doc('games/g1');
    const b = db('bob').doc('games/g1');
    await assertFails(b.update({ moves: ['e7e5'], blackMs: 300000, lastMoveAt: ts(), drawOffer: null }));
    await assertSucceeds(a.update({ moves: ['e2e4'], whiteMs: 299000, lastMoveAt: ts(), drawOffer: null }));
    await assertFails(a.update({ moves: ['e2e4', 'd2d4'], whiteMs: 299000, lastMoveAt: ts(), drawOffer: null }));
    await assertSucceeds(b.update({ moves: ['e2e4', 'e7e5'], blackMs: 299500, lastMoveAt: ts(), drawOffer: null }));
  });

  test("earlier moves can't be rewritten and junk isn't a move", async () => {
    await seedUsers('alice', 'bob');
    await seedGame('g2', { moves: ['e2e4', 'e7e5'] });
    const a = db('alice').doc('games/g2');
    await assertFails(a.update({ moves: ['d2d4', 'e7e5', 'g1f3'], whiteMs: 299000, lastMoveAt: ts(), drawOffer: null }));
    await assertFails(a.update({ moves: ['e2e4', 'e7e5', 'hello'], whiteMs: 299000, lastMoveAt: ts(), drawOffer: null }));
    await assertSucceeds(a.update({ moves: ['e2e4', 'e7e5', 'e7e8q'], whiteMs: 299000, lastMoveAt: ts(), drawOffer: null }));
  });

  test("a player can't add time or touch the opponent's clock", async () => {
    await seedUsers('alice', 'bob');
    await seedGame('g3', { lastMoveAt: Timestamp.fromMillis(Date.now() - 20000) });
    const a = db('alice').doc('games/g3');
    // 20 s used: 280 s left; 3 s grace is allowed for network delay.
    await assertFails(a.update({ moves: ['e2e4'], whiteMs: 300000, lastMoveAt: ts(), drawOffer: null }));
    await assertFails(a.update({ moves: ['e2e4'], whiteMs: 270000, blackMs: 999999, lastMoveAt: ts(), drawOffer: null }));
    await assertSucceeds(a.update({ moves: ['e2e4'], whiteMs: 281000, lastMoveAt: ts(), drawOffer: null }));
  });

  test("a flagged player can't move; the opponent claims the win", async () => {
    await seedUsers('alice', 'bob');
    await seedGame('g4', {
      moves: ['e2e4', 'e7e5'],
      whiteMs: 1000,
      lastMoveAt: Timestamp.fromMillis(Date.now() - 10000),
    });
    const a = db('alice').doc('games/g4');
    await assertFails(a.update({ moves: ['e2e4', 'e7e5', 'g1f3'], whiteMs: 0, lastMoveAt: ts(), drawOffer: null }));
    const finish = (winner, result) => ({
      status: 'finished', result, winner, reason: 'timeout', drawOffer: null, finishedAt: ts(),
    });
    // The player who ran out can't call it a draw.
    await assertFails(a.update(finish(null, '1/2-1/2')));
    await assertSucceeds(db('bob').doc('games/g4').update(finish('bob', '0-1')));
  });

  test("time can't be claimed early, and before two moves it's an abort", async () => {
    await seedUsers('alice', 'bob');
    await seedGame('g5', { moves: ['e2e4', 'e7e5'] });
    await assertFails(
      db('bob').doc('games/g5').update({
        status: 'finished', result: '0-1', winner: 'bob', reason: 'timeout', drawOffer: null, finishedAt: ts(),
      }),
    );
    await seedGame('g6', { whiteMs: 1000, lastMoveAt: Timestamp.fromMillis(Date.now() - 5000) });
    await assertFails(
      db('bob').doc('games/g6').update({
        status: 'finished', result: '0-1', winner: 'bob', reason: 'timeout', drawOffer: null, finishedAt: ts(),
      }),
    );
    await assertSucceeds(
      db('bob').doc('games/g6').update({ status: 'aborted', drawOffer: null, finishedAt: ts() }),
    );
  });

  test('checkmate can only be claimed by the mover, as a win for themselves', async () => {
    await seedUsers('alice', 'bob');
    await seedGame('g7', { moves: ['f2f3', 'e7e5', 'g2g4'] });
    const b = db('bob').doc('games/g7');
    const mate = { moves: ['f2f3', 'e7e5', 'g2g4', 'd8h4'], blackMs: 299000, lastMoveAt: ts(), drawOffer: null };
    await assertFails(b.update({ ...mate, status: 'finished', result: '1-0', winner: 'alice', reason: 'checkmate', finishedAt: ts() }));
    await assertSucceeds(b.update({ ...mate, status: 'finished', result: '0-1', winner: 'bob', reason: 'checkmate', finishedAt: ts() }));
  });
});

describe('resign, draws and rating', () => {
  const resignBy = (winner) => ({
    status: 'finished', result: winner === 'alice' ? '1-0' : '0-1', winner,
    reason: 'resignation', drawOffer: null, finishedAt: ts(),
  });

  test("resigning gives the opponent the win, not yourself", async () => {
    await seedUsers('alice', 'bob');
    await seedGame('r1', { moves: ['e2e4', 'e7e5'] });
    await assertFails(db('alice').doc('games/r1').update(resignBy('alice')));
    await assertSucceeds(db('alice').doc('games/r1').update(resignBy('bob')));
    // Finished games can't be changed again.
    await assertFails(db('bob').doc('games/r1').update(resignBy('alice')));
  });

  test('draw offer, decline, offer again and accept', async () => {
    await seedUsers('alice', 'bob');
    await seedGame('d1', { moves: ['e2e4', 'e7e5'] });
    const a = db('alice').doc('games/d1');
    const b = db('bob').doc('games/d1');
    await assertSucceeds(a.update({ drawOffer: 'alice' }));
    await assertFails(a.update({
      status: 'finished', result: '1/2-1/2', winner: null, reason: 'agreement', drawOffer: null, finishedAt: ts(),
    }));
    await assertSucceeds(b.update({ drawOffer: null }));
    await assertSucceeds(a.update({ drawOffer: 'alice' }));
    await assertSucceeds(b.update({
      status: 'finished', result: '1/2-1/2', winner: null, reason: 'agreement', drawOffer: null, finishedAt: ts(),
    }));
  });

  test('each player applies their own rating change exactly once', async () => {
    await seedUsers('alice', 'bob');
    const d = { white: deltas(1200, 1300), black: deltas(1300, 1200) };
    await seedGame('x1', {
      moves: ['e2e4', 'e7e5'], status: 'finished', winner: 'alice', result: '1-0',
      reason: 'resignation', finishedAt: Timestamp.now(), deltas: d,
    });
    const apply = (uid, side, change) => {
      const f = db(uid);
      return f.runTransaction(async (tx) => {
        const u = (await tx.get(f.doc(`users/${uid}`))).data();
        tx.update(f.doc(`users/${uid}`), {
          rating: u.rating + change.rating,
          gamesPlayed: u.gamesPlayed + 1,
          wins: u.wins + (change.win ?? 0),
          draws: u.draws,
          losses: u.losses + (change.loss ?? 0),
          lastRatedGame: 'x1',
        });
        tx.update(f.doc('games/x1'), { [`ratingDone.${side}`]: true });
      });
    };
    // Claiming more than the agreed amount fails.
    await assertFails(apply('alice', 'white', { rating: d.white.win + 10, win: 1 }));
    // Counting a loss as a win fails.
    await assertFails(apply('bob', 'black', { rating: d.black.win, win: 1 }));
    await assertSucceeds(apply('alice', 'white', { rating: d.white.win, win: 1 }));
    await assertSucceeds(apply('bob', 'black', { rating: d.black.loss, loss: 1 }));
    // Second time: refused.
    await assertFails(apply('alice', 'white', { rating: d.white.win, win: 1 }));
    // Marking done without updating the profile: refused.
    await assertFails(db('alice').doc('games/x1').update({ 'ratingDone.white': true }));
  });

  test('casual games change no rating', async () => {
    await seedUsers('alice', 'bob');
    await seedGame('x2', {
      status: 'finished', winner: 'alice', result: '1-0', reason: 'resignation',
      finishedAt: Timestamp.now(), rated: false,
    });
    const f = db('alice');
    await assertFails(
      f.runTransaction(async (tx) => {
        tx.update(f.doc('users/alice'), {
          rating: 1216, gamesPlayed: 1, wins: 1, draws: 0, losses: 0, lastRatedGame: 'x2',
        });
        tx.update(f.doc('games/x2'), { 'ratingDone.white': true });
      }),
    );
  });
});

describe('game lists', () => {
  test('a player can list their own games, not all games', async () => {
    await seedUsers('alice', 'bob');
    await seedGame('l1');
    await assertSucceeds(
      db('alice').collection('games').where('players', 'array-contains', 'alice')
        .where('status', 'in', ['pending', 'active']).get(),
    );
    await assertFails(db('alice').collection('games').get());
  });

  test('leaderboard is readable by signed-in players only', async () => {
    await seedUsers('alice');
    await assertSucceeds(db('bob').collection('users').orderBy('rating', 'desc').limit(50).get());
    await assertFails(env.unauthenticatedContext().firestore().collection('users').get());
  });
});

describe('old phone number entries', () => {
  const anon = (uid) =>
    env
      .authenticatedContext(uid, { firebase: { sign_in_provider: 'anonymous' } })
      .firestore();
  const claim = (uid) => ({ uid, createdAt: ts() });

  test('nobody reserves a number any more', async () => {
    await assertFails(anon('dave').doc('phones/998912719555').set(claim('dave')));
    await assertFails(db('alice').doc('phones/998912719555').set(claim('alice')));
  });

  test('the holder of an old entry can still free it', async () => {
    await env.withSecurityRulesDisabled((ctx) =>
      ctx.firestore().doc('phones/998912719555').set({ uid: 'dave', createdAt: new Date() }),
    );
    await assertSucceeds(anon('dave').doc('phones/998912719555').get());
    await assertFails(anon('erin').doc('phones/998912719555').get());
    await assertFails(anon('erin').doc('phones/998912719555').delete());
    await assertSucceeds(anon('dave').doc('phones/998912719555').delete());
  });
});
