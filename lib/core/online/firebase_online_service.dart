import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../chess/chess_game.dart';
import 'online_game_logic.dart';
import 'online_models.dart';
import 'online_service.dart';
import 'phone_number.dart';

/// [OnlineService] on Firebase Auth and Cloud Firestore.
///
/// Collections (see firestore.rules for who may write what):
/// - `users/{uid}` public profile and rating
/// - `users/{uid}/private/progress` lessons, XP, puzzles
/// - `users/{uid}/friends/{friendUid}`
/// - `users/{uid}/devices/{token}` push tokens
/// - `friendCodes/{code}` reserves a friend code for one player
/// - `friendRequests/{from}_{to}`
/// - `queue/{uid}` players waiting for an opponent
/// - `games/{id}`
class FirebaseOnlineService extends OnlineService {
  FirebaseOnlineService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _db = firestore ?? FirebaseFirestore.instance {
    _authSub = _auth.authStateChanges().listen(_onAuth);
  }

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  late final StreamSubscription<User?> _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _profileSub;
  Timer? _presenceTimer;

  OnlineUser? _user;
  PlayerProfile? _profile;
  Duration _offset = Duration.zero;

  /// Name typed on the sign-up form, used when the profile is created.
  String? _pendingName;

  /// Profile setup of the current sign-in, so a phone sign-in can wait
  /// for it before it reserves the number.
  Future<void>? _setup;
  String? _setupUid;

  /// Digits (`998...`) of this account's phone number: verified by an SMS
  /// code, or reserved in `phones/{digits}` by this account.
  String? _phone;
  bool _phoneVerified = false;

  @override
  bool get isAvailable => true;
  @override
  OnlineUser? get user => _user;
  @override
  PlayerProfile? get profile => _profile;
  @override
  Duration get serverTimeOffset => _offset;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');
  CollectionReference<Map<String, dynamic>> get _games =>
      _db.collection('games');
  CollectionReference<Map<String, dynamic>> get _queue =>
      _db.collection('queue');
  CollectionReference<Map<String, dynamic>> get _phones =>
      _db.collection('phones');
  CollectionReference<Map<String, dynamic>> get _requests =>
      _db.collection('friendRequests');

  String get _uid {
    final String? id = _user?.uid;
    if (id == null) throw const OnlineException('not-signed-in');
    return id;
  }

  // ------------------------------------------------------------ helpers

  static DateTime? _date(Object? v) {
    if (v is Timestamp) return v.toDate();
    return defaultDateReader(v);
  }

  /// Replaces [kServerTime] with the server's timestamp.
  static Map<String, dynamic> _fs(Map<String, dynamic> data) =>
      data.map((k, v) => MapEntry(k, _fsValue(v)));

  static Object? _fsValue(Object? v) {
    if (identical(v, kServerTime)) return FieldValue.serverTimestamp();
    if (v is Map<String, dynamic>) return _fs(v);
    return v;
  }

  static OnlineException _map(Object e) {
    if (e is OnlineException) return e;
    if (e is FirebaseAuthException) return OnlineException(e.code, e.message);
    if (e is FirebaseException) {
      return OnlineException(
        e.code == 'unavailable' ? 'network' : e.code,
        e.message,
      );
    }
    return OnlineException('unknown', e.toString());
  }

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } catch (e) {
      throw _map(e);
    }
  }

  // ------------------------------------------------------------- session

  Future<void> _onAuth(User? u) async {
    await _profileSub?.cancel();
    _profileSub = null;
    _presenceTimer?.cancel();
    _profile = null;
    _phone = null;
    _phoneVerified = false;
    if (u == null) {
      _user = null;
      _setup = null;
      _setupUid = null;
      notifyListeners();
      return;
    }
    if (u.phoneNumber != null) {
      _phone = u.phoneNumber!.replaceAll(RegExp(r'[^0-9]'), '');
      _phoneVerified = true;
    }
    _setUser(u);
    final Future<void> setup = _ensureProfile(u).catchError((Object e) {
      debugPrint('Profile setup failed: $e');
    });
    _setup = setup;
    _setupUid = u.uid;
    await setup;
    if (_user?.uid != u.uid) return;
    if (u.isAnonymous && _phone == null) {
      try {
        await _loadReservedPhone(u.uid);
      } catch (e) {
        debugPrint('Phone lookup failed: $e');
      }
      if (_user?.uid != u.uid) return;
    }
    _profileSub = _users.doc(u.uid).snapshots().listen((s) {
      final Map<String, dynamic>? d = s.data();
      if (d == null) return;
      _profile = PlayerProfile.fromMap(s.id, d, readDate: _date);
      notifyListeners();
    }, onError: (Object e) => debugPrint('Profile stream: $e'));
    unawaited(_touchPresence());
    _presenceTimer = Timer.periodic(
      const Duration(minutes: 2),
      (_) => _touchPresence(),
    );
  }

  void _setUser(User u) {
    _user = OnlineUser(
      uid: u.uid,
      displayName: u.displayName,
      email: u.email,
      phone: _phone == null ? u.phoneNumber : formatUzPhone(_phone!),
      photoUrl: u.photoURL,
    );
    notifyListeners();
  }

  /// A device-only phone account: its number, if `phones/{digits}` still
  /// names this account.
  Future<void> _loadReservedPhone(String uid) async {
    final DocumentSnapshot<Map<String, dynamic>> acc = await _users
        .doc(uid)
        .collection('private')
        .doc('account')
        .get();
    final String? digits = uzPhoneDigits('${acc.data()?['phone'] ?? ''}');
    if (digits == null) return;
    final DocumentSnapshot<Map<String, dynamic>> claim = await _phones
        .doc(digits)
        .get();
    if (claim.data()?['uid'] != uid) return;
    _phone = digits;
    final User? u = _auth.currentUser;
    if (u != null && u.uid == uid) _setUser(u);
  }

  @override
  bool get signOutDeletesAccount =>
      (_auth.currentUser?.isAnonymous ?? false) && _user != null;

  @override
  bool get canSeeBestMove => _user != null && _phone == kBestMovePhone;

  Future<void> _ensureProfile(User u) async {
    final DocumentReference<Map<String, dynamic>> ref = _users.doc(u.uid);
    final DocumentSnapshot<Map<String, dynamic>> snap = await ref.get();
    if (snap.exists) return;
    String name = (_pendingName ?? u.displayName ?? '').trim();
    if (name.isEmpty) {
      name = u.email?.split('@').first ?? 'Player';
      if (u.phoneNumber != null && u.email == null) {
        final String p = u.phoneNumber!;
        name = 'Player ${p.substring(p.length - 4)}';
      }
    }
    if (name.length > 24) name = name.substring(0, 24);
    for (int attempt = 0; attempt < 6; attempt++) {
      final String code = newFriendCode();
      final DocumentReference<Map<String, dynamic>> codeRef = _db
          .collection('friendCodes')
          .doc(code);
      try {
        await _db.runTransaction((tx) async {
          final DocumentSnapshot<Map<String, dynamic>> c = await tx.get(
            codeRef,
          );
          if (c.exists) throw const OnlineException('code-taken');
          tx.set(codeRef, <String, dynamic>{'uid': u.uid});
          tx.set(ref, <String, dynamic>{
            'displayName': name,
            'displayNameLower': name.toLowerCase(),
            'rating': 1200,
            'gamesPlayed': 0,
            'wins': 0,
            'losses': 0,
            'draws': 0,
            'friendCode': code,
            'photoUrl': u.photoURL,
            'lastSeen': FieldValue.serverTimestamp(),
            'createdAt': FieldValue.serverTimestamp(),
            'lastRatedGame': null,
          });
        });
        _pendingName = null;
        return;
      } on OnlineException catch (e) {
        if (e.code != 'code-taken') rethrow;
      }
    }
    throw const OnlineException('unknown', 'Could not reserve a friend code');
  }

  /// Marks the player online and measures the server clock offset.
  Future<void> _touchPresence() async {
    final String? uid = _user?.uid;
    if (uid == null) return;
    try {
      final DateTime sent = DateTime.now();
      await _users.doc(uid).update(<String, dynamic>{
        'lastSeen': FieldValue.serverTimestamp(),
        'helpReady': kRatedHelp,
      });
      final DocumentSnapshot<Map<String, dynamic>> s = await _users
          .doc(uid)
          .get(const GetOptions(source: Source.server));
      final DateTime got = DateTime.now();
      final DateTime? server = _date(s.data()?['lastSeen']);
      if (server != null) {
        final DateTime mid = sent.add(got.difference(sent) ~/ 2);
        _offset = server.difference(mid);
      }
    } catch (e) {
      debugPrint('Presence update failed: $e');
    }
  }

  // ------------------------------------------------------------ accounts

  @override
  Future<void> signInWithEmail(String email, String password) => _guard(
    () => _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    ),
  );

  @override
  Future<void> signUpWithEmail(String name, String email, String password) =>
      _guard(() async {
        _pendingName = name.trim();
        final UserCredential c = await _auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        if (name.trim().isNotEmpty) {
          await c.user?.updateDisplayName(name.trim());
        }
      });

  @override
  Future<void> sendPasswordReset(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email.trim()));

  @override
  Future<void> signInWithGoogle() => _guard(() async {
    final GoogleAuthProvider p = GoogleAuthProvider()
      ..setCustomParameters(<String, String>{'prompt': 'select_account'});
    if (kIsWeb) {
      await _auth.signInWithPopup(p);
    } else {
      await _auth.signInWithProvider(p);
    }
  });

  @override
  Future<void> signInWithApple() => _guard(() async {
    final AppleAuthProvider p = AppleAuthProvider()
      ..addScope('email')
      ..addScope('name');
    if (kIsWeb) {
      await _auth.signInWithPopup(p);
    } else {
      await _auth.signInWithProvider(p);
    }
  });

  @override
  Future<PhoneVerification> startPhoneSignIn(String phoneNumber) => _guard(
    () async {
      if (kIsWeb) {
        final ConfirmationResult r = await _auth.signInWithPhoneNumber(
          phoneNumber,
        );
        return _WebPhoneVerification(r);
      }
      final Completer<PhoneVerification> done = Completer<PhoneVerification>();
      final _MobilePhoneVerification v = _MobilePhoneVerification(_auth);
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (PhoneAuthCredential cred) async {
          try {
            await _auth.signInWithCredential(cred);
            v.completed = true;
            if (!done.isCompleted) done.complete(v);
          } catch (e) {
            if (!done.isCompleted) done.completeError(_map(e));
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          if (!done.isCompleted) done.completeError(_map(e));
        },
        codeSent: (String id, int? resendToken) {
          v.verificationId = id;
          if (!done.isCompleted) done.complete(v);
        },
        codeAutoRetrievalTimeout: (String id) {
          v.verificationId ??= id;
        },
      );
      return done.future;
    },
  );

  @override
  Future<void> signInWithPhoneNumber(String phoneNumber) => _guard(() async {
    final String? digits = uzPhoneDigits(phoneNumber);
    if (digits == null) throw const OnlineException('invalid-phone-number');
    User? u = _auth.currentUser;
    if (u != null && !u.isAnonymous) throw const OnlineException('signed-in');
    final bool fresh = u == null;
    if (fresh) {
      _pendingName = 'Player ${digits.substring(digits.length - 4)}';
      u = (await _auth.signInAnonymously()).user;
    }
    if (u == null) throw const OnlineException('unknown');
    final String uid = u.uid;
    // Wait for the profile, so the number is reserved by a full account.
    for (int i = 0; i < 100 && _setupUid != uid; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    await _setup;
    final DocumentReference<Map<String, dynamic>> claim = _phones.doc(digits);
    try {
      await _db.runTransaction((tx) async {
        // Another account's reservation can't be read: that is "taken".
        final DocumentSnapshot<Map<String, dynamic>> s = await tx.get(claim);
        if (s.exists && s.data()?['uid'] != uid) {
          throw const OnlineException('phone-taken');
        }
        if (!s.exists) {
          tx.set(claim, <String, dynamic>{
            'uid': uid,
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
        tx.set(_users.doc(uid).collection('private').doc('account'), {
          'phone': '+$digits',
        });
      });
    } catch (e) {
      final OnlineException err =
          e is FirebaseException && e.code == 'permission-denied'
          ? const OnlineException('phone-taken')
          : _map(e);
      // A new device-only account that couldn't get its number is removed.
      if (fresh) {
        try {
          await _removeAccount(uid);
        } catch (e) {
          debugPrint('Removing the unused account failed: $e');
        }
      }
      throw err;
    }
    _phone = digits;
    final User? now = _auth.currentUser;
    if (now != null && now.uid == uid) _setUser(now);
  });

  @override
  Future<void> signOut() async {
    await cancelMatchmaking();
    if (signOutDeletesAccount) {
      // Nobody could sign back in to it: free the number and remove it.
      try {
        await _removeAccount(_uid);
        return;
      } catch (e) {
        debugPrint('Removing the phone account failed: $e');
      }
    }
    await _auth.signOut();
  }

  @override
  Future<void> updateDisplayName(String name) => _guard(() async {
    final String n = name.trim();
    if (n.isEmpty || n.length > 24) throw const OnlineException('bad-name');
    await _auth.currentUser?.updateDisplayName(n);
    await _users.doc(_uid).update(<String, dynamic>{
      'displayName': n,
      'displayNameLower': n.toLowerCase(),
    });
  });

  @override
  Future<void> deleteAccount() => _guard(() async {
    await cancelMatchmaking();
    await _removeAccount(_uid);
  });

  /// Deletes the player's data, their reserved number and the sign-in.
  Future<void> _removeAccount(String uid) async {
    String? code = _profile?.friendCode;
    if (code == null || code.isEmpty) {
      final DocumentSnapshot<Map<String, dynamic>> me = await _users
          .doc(uid)
          .get();
      code = me.data()?['friendCode'] as String?;
    }
    final String? phone = _phoneVerified ? null : _phone;
    final WriteBatch b = _db.batch();
    b.delete(_users.doc(uid).collection('private').doc('progress'));
    b.delete(_users.doc(uid).collection('private').doc('account'));
    if (code != null && code.isNotEmpty) {
      b.delete(_db.collection('friendCodes').doc(code));
    }
    if (phone != null) b.delete(_phones.doc(phone));
    b.delete(_users.doc(uid));
    await b.commit();
    final User? u = _auth.currentUser;
    if (u != null && u.uid == uid) {
      await u.delete();
      if (_auth.currentUser != null) await _auth.signOut();
    }
  }

  // ------------------------------------------------------------ progress

  DocumentReference<Map<String, dynamic>> get _progressRef =>
      _users.doc(_uid).collection('private').doc('progress');

  @override
  Future<SyncedProgress?> loadProgress() => _guard(() async {
    final DocumentSnapshot<Map<String, dynamic>> s = await _progressRef.get();
    final Map<String, dynamic>? d = s.data();
    return d == null ? null : SyncedProgress.fromMap(d);
  });

  @override
  Future<void> saveProgress(SyncedProgress progress) => _guard(
    () => _progressRef.set(<String, dynamic>{
      ...progress.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    }),
  );

  // --------------------------------------------------------- matchmaking

  Completer<String?>? _matchWait;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _queueSub;
  Timer? _queueTimer;

  @override
  Future<String?> findMatch(TimeControl tc) => _guard(() async {
    final String uid = _uid;
    final PlayerProfile me = _profile ?? await _requireProfile(uid);
    await cancelMatchmaking();
    final Completer<String?> wait = Completer<String?>();
    _matchWait = wait;

    final String? direct = await _tryMatch(me, tc, null);
    if (direct != null) {
      _matchWait = null;
      return direct;
    }
    if (wait.isCompleted) return wait.future;

    final DocumentReference<Map<String, dynamic>> mine = _queue.doc(uid);
    await mine.set(<String, dynamic>{
      'uid': uid,
      'name': me.displayName,
      'rating': me.rating,
      'tcKey': tc.key,
      'open': true,
      'gameId': null,
      'heartbeat': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    final DateTime joined = serverNow();
    _queueSub = mine.snapshots().listen((s) {
      final String? gameId = s.data()?['gameId'] as String?;
      if (gameId != null && !wait.isCompleted) {
        wait.complete(gameId);
        _stopQueue(deleteDoc: true);
      }
    });
    int tick = 0;
    _queueTimer = Timer.periodic(const Duration(seconds: 4), (_) async {
      if (wait.isCompleted) return;
      tick++;
      try {
        if (tick % 3 == 0) {
          await mine.update(<String, dynamic>{
            'heartbeat': FieldValue.serverTimestamp(),
          });
        }
        // Two players can join at the same moment and both wait: the
        // one who joined later picks up the earlier one.
        final String? id = await _tryMatch(me, tc, joined);
        if (id != null && !wait.isCompleted) {
          wait.complete(id);
          _stopQueue(deleteDoc: false);
        }
      } catch (e) {
        debugPrint('Matchmaking tick: $e');
      }
    });
    return wait.future;
  });

  Future<PlayerProfile> _requireProfile(String uid) async {
    final PlayerProfile? p = await getProfile(uid);
    if (p == null) throw const OnlineException('no-profile');
    return p;
  }

  /// Looks for a waiting opponent and starts a game with them.
  /// [joinedBefore] limits the search to players who joined earlier.
  Future<String?> _tryMatch(
    PlayerProfile me,
    TimeControl tc,
    DateTime? joinedBefore,
  ) async {
    final QuerySnapshot<Map<String, dynamic>> q = await _queue
        .where('tcKey', isEqualTo: tc.key)
        .where('open', isEqualTo: true)
        .orderBy('heartbeat', descending: true)
        .limit(20)
        .get(const GetOptions(source: Source.server));
    final DateTime now = serverNow();
    final List<QueryDocumentSnapshot<Map<String, dynamic>>> fresh = [
      for (final QueryDocumentSnapshot<Map<String, dynamic>> d in q.docs)
        if (d.id != me.uid &&
            (_date(d.data()['heartbeat'])
                    ?.isAfter(now.subtract(const Duration(seconds: 30))) ??
                false) &&
            (joinedBefore == null ||
                (_date(d.data()['createdAt'])?.isBefore(joinedBefore) ??
                    false)))
          d,
    ];
    fresh.sort(
      (a, b) => ((a.data()['rating'] as num) - me.rating).abs().compareTo(
        ((b.data()['rating'] as num) - me.rating).abs(),
      ),
    );
    for (final QueryDocumentSnapshot<Map<String, dynamic>> cand in fresh) {
      try {
        final String? id = await _db.runTransaction((tx) async {
          final DocumentSnapshot<Map<String, dynamic>> c = await tx.get(
            cand.reference,
          );
          final Map<String, dynamic>? cd = c.data();
          if (cd == null || cd['open'] != true || cd['gameId'] != null) {
            return null;
          }
          final DocumentSnapshot<Map<String, dynamic>> oppSnap = await tx.get(
            _users.doc(cand.id),
          );
          final DocumentSnapshot<Map<String, dynamic>> meSnap = await tx.get(
            _users.doc(me.uid),
          );
          final DocumentSnapshot<Map<String, dynamic>> myQueue = await tx.get(
            _queue.doc(me.uid),
          );
          if (!oppSnap.exists || !meSnap.exists) return null;
          final PlayerProfile opp = PlayerProfile.fromMap(
            cand.id,
            oppSnap.data()!,
          );
          final PlayerProfile self = PlayerProfile.fromMap(
            me.uid,
            meSnap.data()!,
          );
          final (PlayerProfile w, PlayerProfile b) = assignColors(self, opp);
          final DocumentReference<Map<String, dynamic>> gameRef = _games.doc();
          tx.set(
            gameRef,
            _fs(
              newGameData(
                white: w,
                black: b,
                tc: tc,
                createdBy: me.uid,
                rated: true,
              ),
            ),
          );
          tx.update(cand.reference, <String, dynamic>{
            'open': false,
            'gameId': gameRef.id,
          });
          if (myQueue.exists) tx.delete(myQueue.reference);
          return gameRef.id;
        });
        if (id != null) return id;
      } catch (e) {
        debugPrint('Match attempt failed: $e');
      }
    }
    return null;
  }

  void _stopQueue({required bool deleteDoc}) {
    _queueSub?.cancel();
    _queueSub = null;
    _queueTimer?.cancel();
    _queueTimer = null;
    final String? uid = _user?.uid;
    if (deleteDoc && uid != null) {
      _queue.doc(uid).delete().catchError((Object _) {});
    }
  }

  @override
  Future<void> cancelMatchmaking() async {
    final Completer<String?>? w = _matchWait;
    _matchWait = null;
    _stopQueue(deleteDoc: true);
    if (w != null && !w.isCompleted) w.complete(null);
  }

  // --------------------------------------------------------------- games

  OnlineGameData _game(DocumentSnapshot<Map<String, dynamic>> s) =>
      OnlineGameData.fromMap(s.id, s.data()!, readDate: _date);

  @override
  Stream<OnlineGameData?> watchGame(String gameId) => _games
      .doc(gameId)
      .snapshots(includeMetadataChanges: false)
      .map((s) => s.exists ? _game(s) : null);

  @override
  Stream<List<OnlineGameData>> watchMyGames() {
    final String? uid = _user?.uid;
    if (uid == null) return Stream.value(const <OnlineGameData>[]);
    return _games
        .where('players', arrayContains: uid)
        .where('status', whereIn: <String>['pending', 'active'])
        .snapshots()
        .map((q) => [for (final d in q.docs) _game(d)]);
  }

  @override
  Future<List<OnlineGameData>> recentGames({int limit = 30}) =>
      _guard(() async {
        final QuerySnapshot<Map<String, dynamic>> q = await _games
            .where('players', arrayContains: _uid)
            .where('status', isEqualTo: 'finished')
            .orderBy('finishedAt', descending: true)
            .limit(limit)
            .get();
        return [for (final d in q.docs) _game(d)];
      });

  Future<void> _update(OnlineGameData g, Map<String, dynamic> data) =>
      _guard(() => _games.doc(g.id).update(_fs(data)));

  @override
  Future<void> sendMove(
    OnlineGameData game,
    String uci, {
    GameResult? result,
  }) async {
    try {
      await _games
          .doc(game.id)
          .update(_fs(moveUpdate(game, uci, serverNow(), result: result)));
    } on FirebaseException catch (e) {
      if (e.code != 'permission-denied') throw _map(e);
      // The clock guess may have been a little off: check the game again
      // and resend with a smaller remaining time.
      final DocumentSnapshot<Map<String, dynamic>> s = await _games
          .doc(game.id)
          .get(const GetOptions(source: Source.server));
      if (!s.exists) throw const OnlineException('not-found');
      final OnlineGameData fresh = _game(s);
      if (!fresh.isActive ||
          fresh.ply != game.ply ||
          fresh.uidToMove != _user?.uid) {
        throw const OnlineException('stale');
      }
      await _update(
        fresh,
        moveUpdate(
          fresh,
          uci,
          serverNow(),
          result: result,
          penaltyMs: kClockGraceMs,
        ),
      );
    }
  }

  @override
  Future<void> resign(OnlineGameData game) =>
      _update(game, resignUpdate(game, _uid));

  @override
  Future<void> offerDraw(OnlineGameData game) =>
      _update(game, offerDrawUpdate(_uid));

  @override
  Future<void> answerDraw(OnlineGameData game, bool accept) =>
      _update(game, answerDrawUpdate(game, accept));

  @override
  Future<void> claimTimeout(OnlineGameData game) =>
      _update(game, timeoutUpdate(game));

  @override
  Future<void> abort(OnlineGameData game) => _update(game, abortUpdate());

  @override
  Future<void> applyRating(OnlineGameData game) => _guard(() async {
    final String uid = _uid;
    await _db.runTransaction((tx) async {
      final DocumentSnapshot<Map<String, dynamic>> gs = await tx.get(
        _games.doc(game.id),
      );
      final DocumentSnapshot<Map<String, dynamic>> us = await tx.get(
        _users.doc(uid),
      );
      if (!gs.exists || !us.exists) return;
      final OnlineGameData g = _game(gs);
      final PlayerProfile me = PlayerProfile.fromMap(uid, us.data()!);
      final Map<String, dynamic>? change = ratingUpdate(g, uid, me);
      final PieceSide? side = g.sideOf(uid);
      if (change == null || side == null) return;
      tx.update(_users.doc(uid), change);
      tx.update(_games.doc(g.id), <String, dynamic>{
        'ratingDone.${side.name}': true,
      });
    });
  });

  // ------------------------------------------------------------- friends

  @override
  Stream<List<FriendInfo>> watchFriends() {
    final String? uid = _user?.uid;
    if (uid == null) return Stream.value(const <FriendInfo>[]);
    return _users
        .doc(uid)
        .collection('friends')
        .snapshots()
        .map(
          (q) =>
              [
                for (final d in q.docs)
                  FriendInfo(
                    uid: d.id,
                    name: (d.data()['name'] as String?) ?? '',
                    since: _date(d.data()['since']),
                  ),
              ]..sort(
                (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
              ),
        );
  }

  @override
  Stream<List<FriendRequest>> watchFriendRequests() {
    final String? uid = _user?.uid;
    if (uid == null) return Stream.value(const <FriendRequest>[]);
    return _requests
        .where('to', isEqualTo: uid)
        .snapshots()
        .map(
          (q) => [
            for (final d in q.docs)
              FriendRequest.fromMap(d.data(), readDate: _date),
          ],
        );
  }

  @override
  Future<PlayerProfile?> findPlayerByCode(String code) => _guard(() async {
    final String c = normalizeFriendCode(code);
    if (c.length != 6) return null;
    final DocumentSnapshot<Map<String, dynamic>> s = await _db
        .collection('friendCodes')
        .doc(c)
        .get();
    final String? uid = s.data()?['uid'] as String?;
    return uid == null ? null : getProfile(uid);
  });

  @override
  Future<PlayerProfile?> getProfile(String uid) => _guard(() async {
    final DocumentSnapshot<Map<String, dynamic>> s = await _users
        .doc(uid)
        .get();
    final Map<String, dynamic>? d = s.data();
    return d == null ? null : PlayerProfile.fromMap(uid, d, readDate: _date);
  });

  @override
  Future<void> sendFriendRequest(PlayerProfile to) => _guard(() async {
    final String uid = _uid;
    if (to.uid == uid) throw const OnlineException('self');
    final PlayerProfile me = _profile ?? await _requireProfile(uid);
    // If they already asked us, accepting is the same as asking back.
    // A query, not a get: the rules refuse to read a request that isn't there.
    final QuerySnapshot<Map<String, dynamic>> back = await _requests
        .where('to', isEqualTo: uid)
        .where('from', isEqualTo: to.uid)
        .limit(1)
        .get(const GetOptions(source: Source.server));
    if (back.docs.isNotEmpty) {
      await answerFriendRequest(
        FriendRequest.fromMap(back.docs.first.data(), readDate: _date),
        true,
      );
      return;
    }
    await _requests.doc(FriendRequest.requestId(uid, to.uid)).set(
      <String, dynamic>{
        'from': uid,
        'to': to.uid,
        'fromName': me.displayName,
        'toName': to.displayName,
        'createdAt': FieldValue.serverTimestamp(),
      },
    );
  });

  @override
  Future<void> answerFriendRequest(FriendRequest r, bool accept) =>
      _guard(() async {
        final String uid = _uid;
        final WriteBatch b = _db.batch();
        if (accept && r.to == uid) {
          final String myName = _profile?.displayName ?? r.toName;
          b.set(_users.doc(uid).collection('friends').doc(r.from), {
            'name': r.fromName,
            'since': FieldValue.serverTimestamp(),
          });
          b.set(_users.doc(r.from).collection('friends').doc(uid), {
            'name': myName,
            'since': FieldValue.serverTimestamp(),
          });
        }
        b.delete(_requests.doc(r.id));
        await b.commit();
      });

  @override
  Future<void> removeFriend(String friendUid) => _guard(() async {
    final String uid = _uid;
    final WriteBatch b = _db.batch();
    b.delete(_users.doc(uid).collection('friends').doc(friendUid));
    b.delete(_users.doc(friendUid).collection('friends').doc(uid));
    await b.commit();
  });

  @override
  Future<String> challenge(
    String friendUid,
    TimeControl tc, {
    bool rated = false,
  }) => _guard(() async {
    final String uid = _uid;
    final PlayerProfile me = await _requireProfile(uid);
    final PlayerProfile friend = await _requireProfile(friendUid);
    final (PlayerProfile w, PlayerProfile b) = assignColors(me, friend);
    final DocumentReference<Map<String, dynamic>> ref = _games.doc();
    await ref.set(
      _fs(
        newGameData(
          white: w,
          black: b,
          tc: tc,
          createdBy: uid,
          rated: rated,
          invitee: friendUid,
        ),
      ),
    );
    return ref.id;
  });

  @override
  Future<void> acceptChallenge(OnlineGameData game) =>
      _update(game, acceptChallengeUpdate());

  @override
  Future<void> declineChallenge(OnlineGameData game) =>
      _update(game, declineChallengeUpdate());

  // ---------------------------------------------------------- game codes

  CollectionReference<Map<String, dynamic>> get _rooms =>
      _db.collection('rooms');

  @override
  Future<String> createRoom(
    TimeControl tc, {
    bool rated = true,
  }) => _guard(() async {
    final String uid = _uid;
    final PlayerProfile me = await _requireProfile(uid);
    final DateTime staleBefore = serverNow().subtract(const Duration(hours: 1));
    for (int attempt = 0; attempt < 8; attempt++) {
      final String code = newRoomCode();
      final DocumentReference<Map<String, dynamic>> ref = _rooms.doc(code);
      try {
        await _db.runTransaction((tx) async {
          final DocumentSnapshot<Map<String, dynamic>> old = await tx.get(ref);
          final Map<String, dynamic>? d = old.data();
          if (d != null && d['uid'] != uid) {
            final DateTime? at = _date(d['createdAt']);
            if (at == null || at.isAfter(staleBefore)) {
              throw const OnlineException('code-taken');
            }
          }
          tx.set(ref, <String, dynamic>{
            'uid': uid,
            'name': me.displayName,
            'tcKey': tc.key,
            'baseMs': tc.baseMs,
            'incMs': tc.incMs,
            'rated': rated,
            'open': true,
            'gameId': null,
            'createdAt': FieldValue.serverTimestamp(),
          });
        });
        return code;
      } on OnlineException catch (e) {
        if (e.code != 'code-taken') rethrow;
      }
    }
    throw const OnlineException('unknown', 'Could not reserve a game code');
  });

  @override
  Stream<String?> watchRoom(String code) =>
      _rooms.doc(code).snapshots().map((s) => s.data()?['gameId'] as String?);

  @override
  Future<String> joinRoom(String code) => _guard(() async {
    final String uid = _uid;
    final String c = normalizeRoomCode(code);
    if (c.length != kRoomCodeLength) throw const OnlineException('not-found');
    final DocumentReference<Map<String, dynamic>> ref = _rooms.doc(c);
    final Map<String, dynamic>? first = (await ref.get()).data();
    if (first == null) throw const OnlineException('not-found');
    final String host = first['uid'] as String;
    if (host == uid) throw const OnlineException('self');
    if (first['open'] != true) throw const OnlineException('room-closed');
    final PlayerProfile me = await _requireProfile(uid);
    final PlayerProfile other = await _requireProfile(host);
    final DocumentReference<Map<String, dynamic>> game = _games.doc();
    await _db.runTransaction((tx) async {
      final Map<String, dynamic>? d = (await tx.get(ref)).data();
      if (d == null) throw const OnlineException('not-found');
      if (d['uid'] != host || d['open'] != true || d['gameId'] != null) {
        throw const OnlineException('room-closed');
      }
      final (PlayerProfile w, PlayerProfile b) = assignColors(me, other);
      tx.set(
        game,
        _fs(
          newGameData(
            white: w,
            black: b,
            tc: TimeControl.fromMs(
              (d['baseMs'] as num).toInt(),
              (d['incMs'] as num).toInt(),
            ),
            createdBy: uid,
            // Rooms from older versions have no flag and stay casual.
            rated: d['rated'] == true,
            room: c,
          ),
        ),
      );
      tx.update(ref, <String, dynamic>{'open': false, 'gameId': game.id});
    });
    return game.id;
  });

  @override
  Future<void> closeRoom(String code) async {
    try {
      await _rooms.doc(code).delete();
    } catch (_) {
      // Already gone, or someone else's room: nothing to take down.
    }
  }

  // --------------------------------------------------------- leaderboard

  @override
  Future<List<PlayerProfile>> leaderboard({int limit = 50}) => _guard(() async {
    final QuerySnapshot<Map<String, dynamic>> q = await _users
        .orderBy('rating', descending: true)
        .limit(limit)
        .get();
    return [
      for (final d in q.docs)
        PlayerProfile.fromMap(d.id, d.data(), readDate: _date),
    ];
  });

  // ------------------------------------------------------- notifications

  @override
  Future<void> saveDeviceToken(String token, {String? locale}) async {
    final String? uid = _user?.uid;
    if (uid == null) return;
    await _users.doc(uid).collection('devices').doc(token).set(
      <String, dynamic>{
        'token': token,
        'platform': kIsWeb ? 'web' : defaultTargetPlatform.name,
        'locale': locale ?? 'uz',
        'updatedAt': FieldValue.serverTimestamp(),
      },
    );
  }

  @override
  Future<void> removeDeviceToken(String token) async {
    final String? uid = _user?.uid;
    if (uid == null) return;
    await _users
        .doc(uid)
        .collection('devices')
        .doc(token)
        .delete()
        .catchError((Object _) {});
  }

  @override
  void dispose() {
    _authSub.cancel();
    _profileSub?.cancel();
    _presenceTimer?.cancel();
    _stopQueue(deleteDoc: false);
    super.dispose();
  }
}

class _WebPhoneVerification implements PhoneVerification {
  _WebPhoneVerification(this._result);

  final ConfirmationResult _result;

  @override
  bool get completed => false;

  @override
  Future<void> confirm(String smsCode) async {
    try {
      await _result.confirm(smsCode.trim());
    } on FirebaseAuthException catch (e) {
      throw OnlineException(e.code, e.message);
    }
  }
}

class _MobilePhoneVerification implements PhoneVerification {
  _MobilePhoneVerification(this._auth);

  final FirebaseAuth _auth;
  String? verificationId;

  @override
  bool completed = false;

  @override
  Future<void> confirm(String smsCode) async {
    final String? id = verificationId;
    if (id == null) throw const OnlineException('invalid-verification-id');
    try {
      await _auth.signInWithCredential(
        PhoneAuthProvider.credential(
          verificationId: id,
          smsCode: smsCode.trim(),
        ),
      );
    } on FirebaseAuthException catch (e) {
      throw OnlineException(e.code, e.message);
    }
  }
}
