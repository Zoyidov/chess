import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../chess/chess_game.dart';
import '../chess/side_choice.dart';
import 'online_game_logic.dart';
import 'online_models.dart';
import 'device_id.dart';
import 'online_service.dart';
import 'phone_number.dart';
import 'username.dart';

/// [OnlineService] on Firebase Auth and Cloud Firestore.
///
/// Collections (see firestore.rules for who may write what):
/// - `users/{uid}` public profile and rating
/// - `users/{uid}/private/progress` lessons, XP, puzzles
/// - `users/{uid}/private/session` the one device signed in to the account
/// - `users/{uid}/friends/{friendUid}`
/// - `users/{uid}/devices/{token}` push tokens
/// - `friendCodes/{code}` reserves a friend code for one player
/// - `friendRequests/{from}_{to}`
/// - `queue/{uid}` players waiting for an opponent
/// - `games/{id}`
class FirebaseOnlineService extends OnlineService {
  FirebaseOnlineService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    String? deviceId,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _db = firestore ?? FirebaseFirestore.instance,
       _deviceId = deviceId ?? newDeviceId() {
    _authSub = _auth.authStateChanges().listen(_onAuth);
  }

  /// This installation (see [loadDeviceId]).
  final String _deviceId;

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

  /// Digits (`998...`) of this account's phone number, from its sign-in.
  String? _phone;

  /// Set by a sign-in on this device: the account moves to this device.
  /// A sign-in restored at app start doesn't take the account back.
  bool _takeSession = false;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _sessionSub;
  bool _signedOutElsewhere = false;

  /// Push token this device saved for the account.
  String? _myToken;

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
    await _sessionSub?.cancel();
    _sessionSub = null;
    _presenceTimer?.cancel();
    _profile = null;
    _phone = null;
    // An anonymous account is left from the old phone sign-in without a
    // password: it counts as signed out until it gets one (see
    // [signUpWithPhone], which keeps its progress).
    if (u == null || u.isAnonymous) {
      _user = null;
      notifyListeners();
      return;
    }
    _phone = phoneFromEmail(u.email);
    if (_phone == null && u.phoneNumber != null) {
      _phone = u.phoneNumber!.replaceAll(RegExp(r'[^0-9]'), '');
    }
    _setUser(u);
    final bool take = _takeSession;
    _takeSession = false;
    try {
      await _ensureProfile(u);
    } catch (e) {
      debugPrint('Profile setup failed: $e');
    }
    if (_user?.uid != u.uid) return;
    if (!await _startSession(u.uid, take: take)) return;
    if (_user?.uid != u.uid) return;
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
      email: _phone == null ? u.email : null,
      phone: _phone == null ? u.phoneNumber : formatUzPhone(_phone!),
      photoUrl: u.photoURL,
    );
    notifyListeners();
  }

  // ------------------------------------------------------- one device

  DocumentReference<Map<String, dynamic>> _sessionRef(String uid) =>
      _users.doc(uid).collection('private').doc('session');

  /// Makes this device the account's device when [take] (a sign-in here),
  /// else checks that it still is one. Then watches for another device
  /// taking the account. False when this device was signed out.
  Future<bool> _startSession(String uid, {required bool take}) async {
    final DocumentReference<Map<String, dynamic>> ref = _sessionRef(uid);
    try {
      if (!take) {
        final DocumentSnapshot<Map<String, dynamic>> s = await ref.get();
        final Object? device = s.data()?['device'];
        if (device != null && device != _deviceId) {
          await _signedOutByOtherDevice(uid);
          return false;
        }
        // Signed in before accounts were kept to one device.
        take = device == null;
      }
      if (take) await _takeAccount(uid);
    } catch (e) {
      // Offline at start: keep the account and check once the stream runs.
      debugPrint('Session check failed: $e');
    }
    if (_user?.uid != uid) return false;
    _sessionSub = ref.snapshots().listen((s) {
      final Object? device = s.data()?['device'];
      if (device != null && device != _deviceId && _user?.uid == uid) {
        unawaited(_signedOutByOtherDevice(uid));
      }
    }, onError: (Object e) => debugPrint('Session stream: $e'));
    return true;
  }

  /// Records this device as the account's one device and stops the push
  /// notifications of the other devices.
  Future<void> _takeAccount(String uid) async {
    await _sessionRef(uid).set(<String, dynamic>{
      'device': _deviceId,
      'platform': kIsWeb ? 'web' : defaultTargetPlatform.name,
      'at': FieldValue.serverTimestamp(),
    });
    final QuerySnapshot<Map<String, dynamic>> devices = await _users
        .doc(uid)
        .collection('devices')
        .get();
    await Future.wait([
      for (final QueryDocumentSnapshot<Map<String, dynamic>> d in devices.docs)
        if (d.data()['device'] != _deviceId) d.reference.delete(),
    ]);
  }

  Future<void> _signedOutByOtherDevice(String uid) async {
    if (_user?.uid != uid) return;
    await _sessionSub?.cancel();
    _sessionSub = null;
    _signedOutElsewhere = true;
    try {
      await cancelMatchmaking();
    } catch (_) {}
    final String? token = _myToken;
    _myToken = null;
    if (token != null) {
      try {
        await _users.doc(uid).collection('devices').doc(token).delete();
      } catch (_) {}
    }
    await _auth.signOut();
  }

  @override
  bool get signedOutElsewhere => _signedOutElsewhere;

  @override
  void acknowledgeSignedOutElsewhere() {
    if (!_signedOutElsewhere) return;
    _signedOutElsewhere = false;
    notifyListeners();
  }

  @override
  bool get canSeeBestMove => _user != null && _phone == kBestMovePhone;

  DocumentReference<Map<String, dynamic>> _nameRef(String key) =>
      _db.collection('usernames').doc(key);

  Future<void> _ensureProfile(User u) async {
    final DocumentReference<Map<String, dynamic>> ref = _users.doc(u.uid);
    final DocumentSnapshot<Map<String, dynamic>> snap = await ref.get();
    if (snap.exists) {
      await _claimOldName(u.uid, snap.data());
      return;
    }
    String name = (_pendingName ?? u.displayName ?? '').trim();
    if (usernameKey(name) == null) {
      final String? phone =
          phoneFromEmail(u.email) ??
          (u.phoneNumber?.replaceAll(RegExp(r'[^0-9]'), ''));
      name = phone != null && phone.length >= 4
          ? 'Player ${phone.substring(phone.length - 4)}'
          : u.email?.split('@').first ?? 'Player';
      if (usernameKey(name) == null) name = 'Player';
    }
    if (name.length > 24) name = name.substring(0, 24).trimRight();
    final List<String> names = nameCandidates(name).toList();
    int tryName = 0;
    for (int attempt = 0; attempt < 30; attempt++) {
      final String code = newFriendCode();
      final DocumentReference<Map<String, dynamic>> codeRef = _db
          .collection('friendCodes')
          .doc(code);
      final String chosen = names[tryName];
      final String key = usernameKey(chosen)!;
      final DocumentReference<Map<String, dynamic>> nameRef = _nameRef(key);
      try {
        await _db.runTransaction((tx) async {
          final DocumentSnapshot<Map<String, dynamic>> c = await tx.get(
            codeRef,
          );
          if (c.exists) throw const OnlineException('code-taken');
          final DocumentSnapshot<Map<String, dynamic>> n = await tx.get(
            nameRef,
          );
          if (n.exists && n.data()?['uid'] != u.uid) {
            throw const OnlineException('name-taken');
          }
          tx.set(codeRef, <String, dynamic>{'uid': u.uid});
          tx.set(nameRef, <String, dynamic>{'uid': u.uid});
          tx.set(ref, <String, dynamic>{
            'displayName': chosen,
            'displayNameLower': key,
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
        if (e.code == 'name-taken' && tryName + 1 < names.length) {
          tryName++;
        } else if (e.code != 'code-taken') {
          rethrow;
        }
      }
    }
    throw const OnlineException('unknown', 'Could not set up the profile');
  }

  /// Profiles made before names were kept to one account: reserve the
  /// current name if nobody else has it yet.
  Future<void> _claimOldName(String uid, Map<String, dynamic>? d) async {
    final String? key = d?['displayNameLower'] as String?;
    if (key == null || usernameKey(key) != key) return;
    try {
      final DocumentReference<Map<String, dynamic>> nameRef = _nameRef(key);
      await _db.runTransaction((tx) async {
        final DocumentSnapshot<Map<String, dynamic>> n = await tx.get(nameRef);
        if (!n.exists) tx.set(nameRef, <String, dynamic>{'uid': uid});
      });
    } catch (e) {
      debugPrint('Name claim skipped: $e');
    }
  }

  /// Throws `name-taken` when another account uses [name].
  Future<void> _checkNameFree(String name) async {
    final String? key = usernameKey(name);
    if (key == null) throw const OnlineException('bad-name');
    final DocumentSnapshot<Map<String, dynamic>> n = await _nameRef(key).get();
    final Object? owner = n.data()?['uid'];
    if (owner != null && owner != _auth.currentUser?.uid) {
      throw const OnlineException('name-taken');
    }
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
  Future<void> signInWithEmail(String email, String password) => _guard(() {
    _takeSession = true;
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  });

  @override
  Future<void> signUpWithEmail(String name, String email, String password) =>
      _guard(() async {
        if (name.trim().isNotEmpty) await _checkNameFree(name);
        _pendingName = name.trim();
        _takeSession = true;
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
    _takeSession = true;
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
    _takeSession = true;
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
  Future<void> signInWithPhone(String phone, String password) =>
      _guard(() async {
        final String? digits = uzPhoneDigits(phone);
        if (digits == null) throw const OnlineException('invalid-phone-number');
        _takeSession = true;
        try {
          await _auth.signInWithEmailAndPassword(
            email: phoneEmail(digits),
            password: password,
          );
        } on FirebaseAuthException catch (e) {
          _takeSession = false;
          const Set<String> wrong = <String>{
            'user-not-found',
            'wrong-password',
            'invalid-credential',
            'invalid-login-credentials',
            'invalid-email',
          };
          if (wrong.contains(e.code)) {
            throw const OnlineException('wrong-phone-or-password');
          }
          rethrow;
        }
      });

  @override
  Future<void> signUpWithPhone(String name, String phone, String password) =>
      _guard(() async {
        final String? digits = uzPhoneDigits(phone);
        if (digits == null) throw const OnlineException('invalid-phone-number');
        final String n = name.trim();
        if (usernameKey(n) == null) throw const OnlineException('bad-name');
        if (password.length < kMinPasswordLength) {
          throw const OnlineException('weak-password');
        }
        await _checkNameFree(n);
        final String email = phoneEmail(digits);
        try {
          final User? old = _auth.currentUser;
          if (old != null && old.isAnonymous) {
            // An account from the old sign-in without a password: give it
            // this number and password, so its progress stays.
            await old.linkWithCredential(
              EmailAuthProvider.credential(email: email, password: password),
            );
            await old.updateDisplayName(n);
            await old.reload();
            _takeSession = true;
            await _onAuth(_auth.currentUser);
            if (_profile?.displayName != n) {
              try {
                await updateDisplayName(n);
              } catch (_) {}
            }
            return;
          }
          _pendingName = n;
          _takeSession = true;
          final UserCredential c = await _auth.createUserWithEmailAndPassword(
            email: email,
            password: password,
          );
          await c.user?.updateDisplayName(n);
        } on FirebaseAuthException catch (e) {
          _takeSession = false;
          _pendingName = null;
          if (e.code == 'email-already-in-use' ||
              e.code == 'credential-already-in-use') {
            throw const OnlineException('phone-taken');
          }
          rethrow;
        }
      });

  @override
  Future<void> signOut() async {
    await cancelMatchmaking();
    final String? uid = _user?.uid;
    if (uid != null) {
      // Leaves the account free for another device without a sign-in race.
      try {
        final DocumentSnapshot<Map<String, dynamic>> s = await _sessionRef(uid)
            .get();
        if (s.data()?['device'] == _deviceId) await _sessionRef(uid).delete();
      } catch (e) {
        debugPrint('Session release failed: $e');
      }
    }
    await _sessionSub?.cancel();
    _sessionSub = null;
    await _auth.signOut();
  }

  @override
  Future<void> updateDisplayName(String name) => _guard(() async {
    final String n = name.trim();
    final String? key = usernameKey(n);
    if (key == null) throw const OnlineException('bad-name');
    final String uid = _uid;
    final DocumentReference<Map<String, dynamic>> me = _users.doc(uid);
    await _db.runTransaction((tx) async {
      final DocumentSnapshot<Map<String, dynamic>> mine = await tx.get(me);
      final String? oldKey = mine.data()?['displayNameLower'] as String?;
      if (oldKey != key) {
        final DocumentReference<Map<String, dynamic>> newRef = _nameRef(key);
        final DocumentSnapshot<Map<String, dynamic>> taken = await tx.get(
          newRef,
        );
        if (taken.exists && taken.data()?['uid'] != uid) {
          throw const OnlineException('name-taken');
        }
        DocumentSnapshot<Map<String, dynamic>>? old;
        if (oldKey != null && usernameKey(oldKey) == oldKey) {
          old = await tx.get(_nameRef(oldKey));
        }
        tx.set(newRef, <String, dynamic>{'uid': uid});
        if (old != null && old.exists && old.data()?['uid'] == uid) {
          tx.delete(old.reference);
        }
      }
      tx.update(me, <String, dynamic>{
        'displayName': n,
        'displayNameLower': key,
      });
    });
    await _auth.currentUser?.updateDisplayName(n);
  });

  @override
  Future<void> deleteAccount() => _guard(() async {
    await cancelMatchmaking();
    await _removeAccount(_uid);
  });

  /// Deletes the player's data and the sign-in.
  Future<void> _removeAccount(String uid) async {
    final DocumentSnapshot<Map<String, dynamic>> me = await _users
        .doc(uid)
        .get();
    String? code = _profile?.friendCode;
    if (code == null || code.isEmpty) {
      code = me.data()?['friendCode'] as String?;
    }
    // Frees the name for someone else, when this account holds it.
    final String? nameKey = me.data()?['displayNameLower'] as String?;
    DocumentReference<Map<String, dynamic>>? nameRef;
    if (nameKey != null && usernameKey(nameKey) == nameKey) {
      try {
        final DocumentSnapshot<Map<String, dynamic>> n = await _nameRef(nameKey)
            .get();
        if (n.data()?['uid'] == uid) nameRef = n.reference;
      } catch (e) {
        debugPrint('Name lookup failed: $e');
      }
    }
    await _sessionSub?.cancel();
    _sessionSub = null;
    final WriteBatch b = _db.batch();
    b.delete(_users.doc(uid).collection('private').doc('progress'));
    b.delete(_users.doc(uid).collection('private').doc('account'));
    b.delete(_sessionRef(uid));
    if (code != null && code.isNotEmpty) {
      b.delete(_db.collection('friendCodes').doc(code));
    }
    if (nameRef != null) b.delete(nameRef);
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
  Future<SyncedProgress> saveProgress(SyncedProgress progress) =>
      _guard(() async {
        final DocumentReference<Map<String, dynamic>> ref = _progressRef;
        // Merged in a transaction, so progress moved in by the server (an
        // old phone account) is never written over with less.
        return _db.runTransaction((tx) async {
          final Map<String, dynamic>? d = (await tx.get(ref)).data();
          final SyncedProgress stored = d == null
              ? progress
              : SyncedProgress.fromMap(d).merge(progress);
          tx.set(ref, <String, dynamic>{
            ...stored.toMap(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
          return stored;
        });
      });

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
  Stream<List<FriendInfo>> watchFollowers() {
    final String? uid = _user?.uid;
    if (uid == null) return Stream.value(const <FriendInfo>[]);
    return _users
        .doc(uid)
        .collection('followers')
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
                (a, b) =>
                    (b.since ?? DateTime(0)).compareTo(a.since ?? DateTime(0)),
              ),
        );
  }

  CollectionReference<Map<String, dynamic>> _notices(String uid) =>
      _users.doc(uid).collection('notifications');

  @override
  Stream<List<AppNotice>> watchNotifications() {
    final String? uid = _user?.uid;
    if (uid == null) return Stream.value(const <AppNotice>[]);
    return _notices(uid)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map(
          (q) => [
            for (final d in q.docs)
              AppNotice.fromMap(d.id, d.data(), readDate: _date),
          ],
        );
  }

  @override
  Future<void> markNotificationsRead(Iterable<String> ids) => _guard(() async {
    final String uid = _uid;
    final WriteBatch b = _db.batch();
    int n = 0;
    for (final String id in ids) {
      b.update(_notices(uid).doc(id), <String, dynamic>{'read': true});
      n++;
    }
    if (n > 0) await b.commit();
  });

  @override
  Future<void> clearNotifications(Iterable<String> ids) => _guard(() async {
    final String uid = _uid;
    final WriteBatch b = _db.batch();
    int n = 0;
    for (final String id in ids) {
      b.delete(_notices(uid).doc(id));
      n++;
    }
    if (n > 0) await b.commit();
  });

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
  Future<PlayerProfile?> findPlayer(String query) => _guard(() async {
    final PlayerProfile? byCode = await findPlayerByCode(query);
    if (byCode != null) return byCode;
    final String? key = usernameKey(query);
    if (key == null) return null;
    final DocumentSnapshot<Map<String, dynamic>> s = await _nameRef(key).get();
    final String? uid = s.data()?['uid'] as String?;
    return uid == null ? null : getProfile(uid);
  });

  @override
  Future<void> follow(PlayerProfile to) => _guard(() async {
    final String uid = _uid;
    if (to.uid == uid) throw const OnlineException('self');
    await _users.doc(uid).collection('friends').doc(to.uid).set(
      <String, dynamic>{
        'name': to.displayName,
        'since': FieldValue.serverTimestamp(),
        'follow': true,
      },
    );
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
    await _users.doc(uid).collection('friends').doc(friendUid).delete();
  });

  @override
  Future<String> challenge(
    String friendUid,
    TimeControl tc, {
    bool rated = false,
    SideChoice side = SideChoice.random,
  }) => _guard(() async {
    final String uid = _uid;
    final PlayerProfile me = await _requireProfile(uid);
    final PlayerProfile friend = await _requireProfile(friendUid);
    final (PlayerProfile w, PlayerProfile b) = colorsFor(me, friend, side);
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
    SideChoice side = SideChoice.random,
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
            'hostSide': side.name,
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
      // The host chose a colour when opening the room; rooms from older
      // versions have none and stay random.
      final (PlayerProfile w, PlayerProfile b) = colorsFor(
        other,
        me,
        SideChoice.parse(d['hostSide']),
      );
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
        'device': _deviceId,
        'updatedAt': FieldValue.serverTimestamp(),
      },
    );
    _myToken = token;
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
    if (_myToken == token) _myToken = null;
  }

  @override
  void dispose() {
    _authSub.cancel();
    _profileSub?.cancel();
    _sessionSub?.cancel();
    _presenceTimer?.cancel();
    _stopQueue(deleteDoc: false);
    super.dispose();
  }
}
