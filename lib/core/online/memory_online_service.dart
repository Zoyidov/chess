import 'dart:async';

import '../chess/chess_game.dart';
import '../chess/side_choice.dart';
import 'online_game_logic.dart';
import 'online_models.dart';
import 'online_service.dart';
import 'phone_number.dart';
import 'username.dart';

/// A shared in-memory "server" for tests and previews. Several
/// [MemoryOnlineService]s can use one backend to play each other.
class MemoryOnlineBackend {
  MemoryOnlineBackend({DateTime Function()? clock})
    : now = clock ?? DateTime.now;

  /// The server clock.
  DateTime Function() now;

  final Map<String, Map<String, dynamic>> users = {};
  final Map<String, SyncedProgress> progress = {};
  final Map<String, Map<String, FriendInfo>> friends = {};
  final Map<String, FriendRequest> requests = {};

  /// Each player's in-app notifications, oldest first.
  final Map<String, List<AppNotice>> notices = {};
  int _noticeIds = 0;

  /// Adds a notification for [uid], as the server does when it sends a push.
  void notify(
    String uid,
    String type,
    String title, {
    String body = '',
    String? gameId,
    String? from,
  }) {
    notices
        .putIfAbsent(uid, () => [])
        .add(
          AppNotice(
            id: 'n${++_noticeIds}',
            type: type,
            text: {
              for (final String l in const ['uz', 'ru', 'en'])
                l: (title: title, body: body),
            },
            gameId: gameId,
            from: from,
            createdAt: now(),
          ),
        );
    changed();
  }

  /// Every follow, in order: the server tells `to` about each one.
  final List<({String from, String to})> follows = [];
  final Map<String, Map<String, dynamic>> games = {};
  final Map<String, Map<String, dynamic>> queue = {};
  final Map<String, Map<String, dynamic>> rooms = {};
  final Map<String, Set<String>> devices = {};
  final Map<String, String> passwords = {};

  /// The one device each account is signed in on.
  final Map<String, String> sessions = {};

  /// Name, lower case, to the one account that uses it.
  final Map<String, String> usernames = {};

  /// Whether [name] is free for [uid].
  bool nameFree(String name, String? uid) {
    final String? key = usernameKey(name);
    if (key == null) return false;
    final String? owner = usernames[key];
    return owner == null || owner == uid;
  }

  int _ids = 0;

  final StreamController<void> _changes = StreamController<void>.broadcast(
    sync: true,
  );

  Stream<void> get changes => _changes.stream;

  void changed() => _changes.add(null);

  String newId() => 'g${++_ids}';

  Map<String, dynamic> resolve(Map<String, dynamic> data) => data.map(
    (k, v) => MapEntry(
      k,
      identical(v, kServerTime)
          ? now()
          : (v is Map<String, dynamic> ? resolve(v) : v),
    ),
  );

  /// Applies an update with dotted keys like `ratingDone.white`.
  void patch(Map<String, dynamic> doc, Map<String, dynamic> update) {
    resolve(update).forEach((k, v) {
      final List<String> path = k.split('.');
      Map<String, dynamic> target = doc;
      for (final String p in path.take(path.length - 1)) {
        target = (target[p] as Map).cast<String, dynamic>();
      }
      target[path.last] = v;
    });
  }

  PlayerProfile? profile(String uid) =>
      users[uid] == null ? null : PlayerProfile.fromMap(uid, users[uid]!);

  OnlineGameData? game(String id) =>
      games[id] == null ? null : OnlineGameData.fromMap(id, games[id]!);

  /// Adds a player directly (test setup).
  PlayerProfile addPlayer(
    String uid,
    String name, {
    int rating = 1200,
    bool helpReady = kRatedHelp,
  }) {
    users[uid] = <String, dynamic>{
      'displayName': name,
      'rating': rating,
      'gamesPlayed': 0,
      'wins': 0,
      'losses': 0,
      'draws': 0,
      'friendCode': newFriendCode(),
      'lastSeen': now(),
      'helpReady': helpReady,
    };
    final String? key = usernameKey(name);
    if (key != null) usernames.putIfAbsent(key, () => uid);
    changed();
    return profile(uid)!;
  }
}

/// [OnlineService] backed by a [MemoryOnlineBackend].
class MemoryOnlineService extends OnlineService {
  MemoryOnlineService(this.backend, {String? signedInAs, String? deviceId})
    : deviceId = deviceId ?? 'd${_devices++}' {
    if (signedInAs != null) _signIn(signedInAs);
    _sub = backend.changes.listen((_) => _onBackend());
  }

  static int _devices = 0;

  final MemoryOnlineBackend backend;

  /// This "device" (see [OnlineService.signedOutElsewhere]).
  final String deviceId;
  late final StreamSubscription<void> _sub;
  OnlineUser? _user;

  /// Digits of this account's phone number (`998...`).
  String? _phone;
  bool _signedOutElsewhere = false;

  void _onBackend() {
    final String? uid = _user?.uid;
    if (uid != null &&
        backend.sessions[uid] != null &&
        backend.sessions[uid] != deviceId) {
      _user = null;
      _phone = null;
      _signedOutElsewhere = true;
    }
    notifyListeners();
  }

  @override
  bool get signedOutElsewhere => _signedOutElsewhere;

  @override
  void acknowledgeSignedOutElsewhere() {
    _signedOutElsewhere = false;
    notifyListeners();
  }

  @override
  bool get isAvailable => true;
  @override
  OnlineUser? get user => _user;
  @override
  PlayerProfile? get profile =>
      _user == null ? null : backend.profile(_user!.uid);
  @override
  Duration get serverTimeOffset => backend.now().difference(DateTime.now());
  @override
  DateTime serverNow() => backend.now();

  String get _uid {
    final String? id = _user?.uid;
    if (id == null) throw const OnlineException('not-signed-in');
    return id;
  }

  void _signIn(String uid, {String? name, String? phone}) {
    if (backend.users[uid] == null) backend.addPlayer(uid, name ?? uid);
    _phone = phone;
    _user = OnlineUser(
      uid: uid,
      displayName: backend.profile(uid)!.displayName,
      phone: phone == null ? null : formatUzPhone(phone),
    );
    // This device takes the account; another one signed in is signed out.
    backend.sessions[uid] = deviceId;
    backend.changed();
  }

  @override
  bool get canSeeBestMove => _user != null && _phone == kBestMovePhone;

  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    yield* backend.changes.map((_) => read());
  }

  // ------------------------------------------------------------ accounts

  @override
  Future<void> signInWithEmail(String email, String password) async {
    final String uid = 'u:${email.trim().toLowerCase()}';
    if (backend.passwords[uid] == null) {
      throw const OnlineException('user-not-found');
    }
    if (backend.passwords[uid] != password) {
      throw const OnlineException('wrong-password');
    }
    _signIn(uid);
  }

  @override
  Future<void> signUpWithEmail(
    String name,
    String email,
    String password,
  ) async {
    final String uid = 'u:${email.trim().toLowerCase()}';
    if (backend.passwords[uid] != null) {
      throw const OnlineException('email-already-in-use');
    }
    if (password.length < 6) throw const OnlineException('weak-password');
    if (name.trim().isNotEmpty && !backend.nameFree(name, uid)) {
      throw const OnlineException('name-taken');
    }
    backend.passwords[uid] = password;
    _signIn(uid, name: name);
  }

  @override
  Future<void> sendPasswordReset(String email) async {}
  @override
  Future<void> signInWithGoogle() async => _signIn('google', name: 'Google');
  @override
  Future<void> signInWithApple() async => _signIn('apple', name: 'Apple');

  @override
  Future<void> signInWithPhone(String phone, String password) async {
    final String? digits = uzPhoneDigits(phone);
    if (digits == null) throw const OnlineException('invalid-phone-number');
    final String uid = 'p:$digits';
    if (backend.passwords[uid] == null || backend.passwords[uid] != password) {
      throw const OnlineException('wrong-phone-or-password');
    }
    _signIn(uid, phone: digits);
  }

  @override
  Future<void> signUpWithPhone(
    String name,
    String phone,
    String password,
  ) async {
    final String? digits = uzPhoneDigits(phone);
    if (digits == null) throw const OnlineException('invalid-phone-number');
    if (usernameKey(name) == null) throw const OnlineException('bad-name');
    final String uid = 'p:$digits';
    if (backend.passwords[uid] != null) {
      throw const OnlineException('phone-taken');
    }
    if (password.length < kMinPasswordLength) {
      throw const OnlineException('weak-password');
    }
    if (!backend.nameFree(name, uid)) throw const OnlineException('name-taken');
    backend.passwords[uid] = password;
    _signIn(uid, name: name.trim(), phone: digits);
  }

  @override
  Future<void> signOut() async {
    await cancelMatchmaking();
    final String? uid = _user?.uid;
    if (uid != null && backend.sessions[uid] == deviceId) {
      backend.sessions.remove(uid);
    }
    _phone = null;
    _user = null;
    notifyListeners();
  }

  @override
  Future<void> updateDisplayName(String name) async {
    final String uid = _uid;
    final String? key = usernameKey(name);
    if (key == null) throw const OnlineException('bad-name');
    if (!backend.nameFree(name, uid)) throw const OnlineException('name-taken');
    final String? oldKey = usernameKey(
      backend.users[uid]!['displayName'] as String? ?? '',
    );
    if (oldKey != null && oldKey != key && backend.usernames[oldKey] == uid) {
      backend.usernames.remove(oldKey);
    }
    backend.usernames[key] = uid;
    backend.users[uid]!['displayName'] = name.trim();
    backend.changed();
  }

  @override
  Future<void> deleteAccount() async {
    final String uid = _uid;
    _phone = null;
    backend.passwords.remove(uid);
    backend.sessions.remove(uid);
    backend.usernames.removeWhere((_, owner) => owner == uid);
    backend.users.remove(uid);
    _user = null;
    backend.changed();
  }

  // ------------------------------------------------------------ progress

  @override
  Future<SyncedProgress?> loadProgress() async => backend.progress[_uid];

  @override
  Future<SyncedProgress> saveProgress(SyncedProgress progress) async {
    final SyncedProgress? old = backend.progress[_uid];
    final SyncedProgress stored = old == null ? progress : old.merge(progress);
    backend.progress[_uid] = stored;
    return stored;
  }

  // --------------------------------------------------------- matchmaking

  Completer<String?>? _wait;
  StreamSubscription<void>? _queueSub;

  @override
  Future<String?> findMatch(TimeControl tc) async {
    final String uid = _uid;
    await cancelMatchmaking();
    for (final MapEntry<String, Map<String, dynamic>> e
        in backend.queue.entries.toList()) {
      final Map<String, dynamic> q = e.value;
      if (e.key == uid || q['open'] != true || q['tcKey'] != tc.key) continue;
      final (PlayerProfile w, PlayerProfile b) = assignColors(
        backend.profile(uid)!,
        backend.profile(e.key)!,
      );
      final String id = backend.newId();
      backend.games[id] = backend.resolve(
        newGameData(white: w, black: b, tc: tc, createdBy: uid, rated: true),
      );
      q['open'] = false;
      q['gameId'] = id;
      backend.changed();
      return id;
    }
    final Completer<String?> wait = Completer<String?>();
    _wait = wait;
    backend.queue[uid] = <String, dynamic>{
      'tcKey': tc.key,
      'open': true,
      'gameId': null,
    };
    _queueSub = backend.changes.listen((_) {
      final String? id = backend.queue[uid]?['gameId'] as String?;
      if (id != null && !wait.isCompleted) {
        backend.queue.remove(uid);
        _queueSub?.cancel();
        wait.complete(id);
      }
    });
    backend.changed();
    return wait.future;
  }

  @override
  Future<void> cancelMatchmaking() async {
    _queueSub?.cancel();
    _queueSub = null;
    final String? uid = _user?.uid;
    if (uid != null) backend.queue.remove(uid);
    final Completer<String?>? w = _wait;
    _wait = null;
    if (w != null && !w.isCompleted) w.complete(null);
  }

  // --------------------------------------------------------------- games

  @override
  Stream<OnlineGameData?> watchGame(String gameId) =>
      _watch(() => backend.game(gameId)).distinct(
        (a, b) => identical(a, b) || (a != null && b != null && _same(a, b)),
      );

  static bool _same(OnlineGameData a, OnlineGameData b) =>
      a.ply == b.ply &&
      a.status == b.status &&
      a.drawOffer == b.drawOffer &&
      a.whiteRatingDone == b.whiteRatingDone &&
      a.blackRatingDone == b.blackRatingDone &&
      a.lastMoveAt == b.lastMoveAt;

  @override
  Stream<List<OnlineGameData>> watchMyGames() => _watch(() {
    final String? uid = _user?.uid;
    return [
      for (final String id in backend.games.keys)
        if (backend.game(id)!.players.contains(uid) &&
            !backend.game(id)!.isOver)
          backend.game(id)!,
    ];
  });

  @override
  Future<List<OnlineGameData>> recentGames({int limit = 30}) async => [
    for (final String id in backend.games.keys)
      if (backend.game(id)!.players.contains(_uid) &&
          backend.game(id)!.status == OnlineGameStatus.finished)
        backend.game(id)!,
  ].reversed.take(limit).toList();

  void _apply(OnlineGameData g, Map<String, dynamic> update) {
    final Map<String, dynamic>? doc = backend.games[g.id];
    if (doc == null) throw const OnlineException('not-found');
    backend.patch(doc, update);
    backend.changed();
  }

  @override
  Future<void> sendMove(
    OnlineGameData game,
    String uci, {
    GameResult? result,
  }) async {
    final OnlineGameData now = backend.game(game.id)!;
    if (!now.isActive || now.uidToMove != _uid || now.ply != game.ply) {
      throw const OnlineException('permission-denied');
    }
    _apply(now, moveUpdate(now, uci, backend.now(), result: result));
  }

  @override
  Future<void> resign(OnlineGameData game) async =>
      _apply(game, resignUpdate(game, _uid));
  @override
  Future<void> offerDraw(OnlineGameData game) async =>
      _apply(game, offerDrawUpdate(_uid));
  @override
  Future<void> answerDraw(OnlineGameData game, bool accept) async =>
      _apply(game, answerDrawUpdate(game, accept));

  @override
  Future<void> claimTimeout(OnlineGameData game) async {
    final OnlineGameData now = backend.game(game.id)!;
    if (!isFlagged(now, backend.now())) {
      throw const OnlineException('permission-denied');
    }
    _apply(now, timeoutUpdate(now));
  }

  @override
  Future<void> abort(OnlineGameData game) async {
    if (game.ply >= 2) throw const OnlineException('permission-denied');
    _apply(game, abortUpdate());
  }

  @override
  Future<void> applyRating(OnlineGameData game) async {
    final String uid = _uid;
    final OnlineGameData g = backend.game(game.id)!;
    final Map<String, dynamic>? change = ratingUpdate(
      g,
      uid,
      backend.profile(uid)!,
    );
    if (change == null) return;
    backend.users[uid]!.addAll(change);
    backend.patch(backend.games[g.id]!, <String, dynamic>{
      'ratingDone.${g.sideOf(uid)!.name}': true,
    });
    backend.changed();
  }

  // ------------------------------------------------------------- friends

  @override
  Stream<List<FriendInfo>> watchFriends() =>
      _watch(() => backend.friends[_user?.uid]?.values.toList() ?? const []);

  @override
  Stream<List<FriendInfo>> watchFollowers() => _watch(() {
    final String? me = _user?.uid;
    if (me == null) return const <FriendInfo>[];
    final List<FriendInfo> out = [
      for (final MapEntry<String, Map<String, FriendInfo>> e
          in backend.friends.entries)
        if (e.key != me && e.value.containsKey(me))
          FriendInfo(
            uid: e.key,
            name: backend.profile(e.key)?.displayName ?? '',
            since: e.value[me]!.since,
          ),
    ];
    out.sort(
      (a, b) => (b.since ?? DateTime(0)).compareTo(a.since ?? DateTime(0)),
    );
    return out;
  });

  @override
  Stream<List<AppNotice>> watchNotifications() => _watch(
    () => (backend.notices[_user?.uid] ?? const <AppNotice>[]).reversed
        .take(50)
        .toList(),
  );

  @override
  Future<void> markNotificationsRead(Iterable<String> ids) async {
    final List<AppNotice>? list = backend.notices[_uid];
    if (list == null) return;
    final Set<String> set = ids.toSet();
    for (int i = 0; i < list.length; i++) {
      final AppNotice n = list[i];
      if (set.contains(n.id) && !n.read) {
        list[i] = AppNotice(
          id: n.id,
          type: n.type,
          text: n.text,
          gameId: n.gameId,
          from: n.from,
          createdAt: n.createdAt,
          read: true,
        );
      }
    }
    backend.changed();
  }

  @override
  Future<void> clearNotifications(Iterable<String> ids) async {
    final Set<String> set = ids.toSet();
    backend.notices[_uid]?.removeWhere((n) => set.contains(n.id));
    backend.changed();
  }

  @override
  Stream<List<FriendRequest>> watchFriendRequests() => _watch(
    () => [
      for (final FriendRequest r in backend.requests.values)
        if (r.to == _user?.uid) r,
    ],
  );

  @override
  Future<PlayerProfile?> findPlayerByCode(String code) async {
    final String c = normalizeFriendCode(code);
    for (final String uid in backend.users.keys) {
      if (backend.users[uid]!['friendCode'] == c) return backend.profile(uid);
    }
    return null;
  }

  @override
  Future<PlayerProfile?> findPlayer(String query) async {
    final PlayerProfile? byCode = await findPlayerByCode(query);
    if (byCode != null) return byCode;
    final String? key = usernameKey(query);
    final String? uid = key == null ? null : backend.usernames[key];
    return uid == null ? null : backend.profile(uid);
  }

  @override
  Future<void> follow(PlayerProfile to) async {
    final String uid = _uid;
    if (to.uid == uid) throw const OnlineException('self');
    backend.friends.putIfAbsent(uid, () => {})[to.uid] = FriendInfo(
      uid: to.uid,
      name: to.displayName,
      since: backend.now(),
    );
    backend.follows.add((from: uid, to: to.uid));
    backend.notify(
      to.uid,
      'follow',
      'New follower',
      body: '${backend.profile(uid)?.displayName ?? ''} started following you',
      from: uid,
    );
  }

  @override
  Future<PlayerProfile?> getProfile(String uid) async => backend.profile(uid);

  @override
  Future<void> sendFriendRequest(PlayerProfile to) async {
    final String uid = _uid;
    if (to.uid == uid) throw const OnlineException('self');
    final FriendRequest? back =
        backend.requests[FriendRequest.requestId(to.uid, uid)];
    if (back != null) return answerFriendRequest(back, true);
    final FriendRequest r = FriendRequest(
      from: uid,
      to: to.uid,
      fromName: profile!.displayName,
      toName: to.displayName,
      createdAt: backend.now(),
    );
    backend.requests[r.id] = r;
    backend.changed();
  }

  @override
  Future<void> answerFriendRequest(FriendRequest r, bool accept) async {
    if (accept) {
      backend.friends.putIfAbsent(r.to, () => {})[r.from] = FriendInfo(
        uid: r.from,
        name: r.fromName,
        since: backend.now(),
      );
      backend.friends.putIfAbsent(r.from, () => {})[r.to] = FriendInfo(
        uid: r.to,
        name: backend.profile(r.to)?.displayName ?? r.toName,
        since: backend.now(),
      );
    }
    backend.requests.remove(r.id);
    backend.changed();
  }

  @override
  Future<void> removeFriend(String uid) async {
    backend.friends[_uid]?.remove(uid);
    backend.changed();
  }

  @override
  Future<String> challenge(
    String friendUid,
    TimeControl tc, {
    bool rated = false,
    SideChoice side = SideChoice.random,
  }) async {
    final (PlayerProfile w, PlayerProfile b) = colorsFor(
      backend.profile(_uid)!,
      backend.profile(friendUid)!,
      side,
    );
    final String id = backend.newId();
    backend.games[id] = backend.resolve(
      newGameData(
        white: w,
        black: b,
        tc: tc,
        createdBy: _uid,
        rated: rated,
        invitee: friendUid,
      ),
    );
    backend.notify(
      friendUid,
      'invite',
      'New challenge',
      body: '${backend.profile(_uid)?.displayName ?? ''} challenged you',
      gameId: id,
      from: _uid,
    );
    return id;
  }

  @override
  Future<String> createRoom(
    TimeControl tc, {
    bool rated = true,
    SideChoice side = SideChoice.random,
  }) async {
    final String uid = _uid;
    String code;
    do {
      code = newRoomCode();
    } while (backend.rooms[code] != null && backend.rooms[code]!['uid'] != uid);
    backend.rooms[code] = <String, dynamic>{
      'uid': uid,
      'baseMs': tc.baseMs,
      'incMs': tc.incMs,
      'rated': rated,
      'hostSide': side.name,
      'open': true,
      'gameId': null,
    };
    backend.changed();
    return code;
  }

  @override
  Stream<String?> watchRoom(String code) =>
      _watch(() => backend.rooms[code]?['gameId'] as String?);

  @override
  Future<String> joinRoom(String code) async {
    final String uid = _uid;
    final Map<String, dynamic>? room = backend.rooms[normalizeRoomCode(code)];
    if (room == null) throw const OnlineException('not-found');
    if (room['uid'] == uid) throw const OnlineException('self');
    if (room['open'] != true) throw const OnlineException('room-closed');
    // The host chose a colour when opening the room.
    final (PlayerProfile w, PlayerProfile b) = colorsFor(
      backend.profile(room['uid'] as String)!,
      backend.profile(uid)!,
      SideChoice.parse(room['hostSide']),
    );
    final String id = backend.newId();
    backend.games[id] = backend.resolve(
      newGameData(
        white: w,
        black: b,
        tc: TimeControl.fromMs(room['baseMs'] as int, room['incMs'] as int),
        createdBy: uid,
        rated: room['rated'] == true,
        room: normalizeRoomCode(code),
      ),
    );
    room['open'] = false;
    room['gameId'] = id;
    backend.changed();
    return id;
  }

  @override
  Future<void> closeRoom(String code) async {
    // Like a real server call, this never runs inside another change event.
    await Future<void>.delayed(Duration.zero);
    if (backend.rooms[code]?['uid'] == _user?.uid) {
      backend.rooms.remove(code);
      backend.changed();
    }
  }

  @override
  Future<void> acceptChallenge(OnlineGameData game) async =>
      _apply(game, acceptChallengeUpdate());
  @override
  Future<void> declineChallenge(OnlineGameData game) async =>
      _apply(game, declineChallengeUpdate());

  @override
  Future<List<PlayerProfile>> leaderboard({int limit = 50}) async {
    final List<PlayerProfile> all = [
      for (final String uid in backend.users.keys) backend.profile(uid)!,
    ]..sort((a, b) => b.rating.compareTo(a.rating));
    return all.take(limit).toList();
  }

  @override
  Future<void> saveDeviceToken(String token, {String? locale}) async {
    backend.devices.putIfAbsent(_uid, () => <String>{}).add(token);
  }

  @override
  Future<void> removeDeviceToken(String token) async {
    backend.devices[_user?.uid]?.remove(token);
  }

  @override
  void dispose() {
    _sub.cancel();
    _queueSub?.cancel();
    super.dispose();
  }
}
