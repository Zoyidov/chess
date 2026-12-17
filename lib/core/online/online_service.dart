import 'package:flutter/widgets.dart';

import '../chess/chess_game.dart';
import '../chess/side_choice.dart';
import 'online_models.dart';

/// Raised for problems the player can fix, with a message key the UI
/// translates (see [OnlineStrings.error]).
class OnlineException implements Exception {
  const OnlineException(this.code, [this.detail]);

  /// e.g. `wrong-password`, `email-already-in-use`, `not-found`,
  /// `network`, `unavailable`, `cancelled`.
  final String code;
  final String? detail;

  @override
  String toString() =>
      'OnlineException($code${detail == null ? '' : ': $detail'})';
}

/// Everything the app does with the server: accounts, online games,
/// friends, ratings and progress. [isAvailable] is false when Firebase is
/// not set up, and the app then works offline (AI, local games, lessons).
abstract class OnlineService extends ChangeNotifier {
  bool get isAvailable;

  /// The signed-in account, or null.
  OnlineUser? get user;

  /// Live public profile of [user].
  PlayerProfile? get profile;

  bool get isSignedIn => user != null;

  /// Difference between the server clock and this device's clock.
  Duration get serverTimeOffset;

  DateTime serverNow() => DateTime.now().add(serverTimeOffset);

  // ------------------------------------------------------------- accounts

  Future<void> signInWithEmail(String email, String password);
  Future<void> signUpWithEmail(String name, String email, String password);
  Future<void> sendPasswordReset(String email);
  Future<void> signInWithGoogle();
  Future<void> signInWithApple();

  /// Signs in to the account of [phone] (+998...) with its password.
  /// Throws `wrong-phone-or-password`.
  Future<void> signInWithPhone(String phone, String password);

  /// Makes an account for [phone] (+998...) with [password]. Throws
  /// `phone-taken` when the number already has an account, and
  /// `weak-password` for a password under six characters.
  Future<void> signUpWithPhone(String name, String phone, String password);

  /// An account is signed in on one device at a time. True once another
  /// device signed in to it and this device was signed out because of
  /// that; [acknowledgeSignedOutElsewhere] clears it after the player
  /// has been told.
  bool get signedOutElsewhere => false;
  void acknowledgeSignedOutElsewhere() {}

  /// This account may see the engine's best move in unrated games. Decided
  /// from the account's phone number as the server keeps it, not from
  /// anything the player can type.
  bool get canSeeBestMove => false;

  Future<void> signOut();
  Future<void> updateDisplayName(String name);

  /// Deletes the account and its public profile.
  Future<void> deleteAccount();

  // ------------------------------------------------------------- progress

  Future<SyncedProgress?> loadProgress();

  /// Stores [progress] merged with what's already stored (nothing is ever
  /// lowered) and returns what is stored now.
  Future<SyncedProgress> saveProgress(SyncedProgress progress);

  // ---------------------------------------------------------- matchmaking

  /// Waits for an opponent with the same [tc]. Completes with the new
  /// game's id, or null when [cancelMatchmaking] is called.
  Future<String?> findMatch(TimeControl tc);
  Future<void> cancelMatchmaking();

  // ---------------------------------------------------------------- games

  Stream<OnlineGameData?> watchGame(String gameId);

  /// Active games and open challenges that involve the player.
  Stream<List<OnlineGameData>> watchMyGames();

  /// The player's last finished games, newest first.
  Future<List<OnlineGameData>> recentGames({int limit = 30});

  Future<void> sendMove(OnlineGameData game, String uci, {GameResult? result});
  Future<void> resign(OnlineGameData game);
  Future<void> offerDraw(OnlineGameData game);
  Future<void> answerDraw(OnlineGameData game, bool accept);
  Future<void> claimTimeout(OnlineGameData game);
  Future<void> abort(OnlineGameData game);

  /// Adds the result of a finished rated game to the player's rating
  /// and stats. Safe to call more than once.
  Future<void> applyRating(OnlineGameData game);

  // -------------------------------------------------------------- friends

  Stream<List<FriendInfo>> watchFriends();

  /// Players who follow this player, newest first.
  Stream<List<FriendInfo>> watchFollowers();

  /// The notifications the server sent, newest first (the last 50).
  Stream<List<AppNotice>> watchNotifications();
  Future<void> markNotificationsRead(Iterable<String> ids);
  Future<void> clearNotifications(Iterable<String> ids);

  /// Requests other players sent to this player.
  Stream<List<FriendRequest>> watchFriendRequests();
  Future<PlayerProfile?> findPlayerByCode(String code);

  /// Finds a player by their friend code or their exact name (case ignored).
  Future<PlayerProfile?> findPlayer(String query);
  Future<PlayerProfile?> getProfile(String uid);

  /// Adds [to] to this player's friends at once, with no request to accept,
  /// and tells them. Either side of a follow can then challenge the other.
  Future<void> follow(PlayerProfile to);
  Future<void> sendFriendRequest(PlayerProfile to);
  Future<void> answerFriendRequest(FriendRequest request, bool accept);

  /// Unfollows: removes [uid] from this player's list only.
  Future<void> removeFriend(String uid);

  /// Sends a game challenge to a friend, playing the colour [side] asks
  /// for. Returns the game id.
  Future<String> challenge(
    String friendUid,
    TimeControl tc, {
    bool rated,
    SideChoice side,
  });
  Future<void> acceptChallenge(OnlineGameData game);
  Future<void> declineChallenge(OnlineGameData game);

  // ------------------------------------------------------- game codes

  /// Opens a game that a friend joins by a short code; the host plays the
  /// colour [side] asks for. Returns the code.
  Future<String> createRoom(TimeControl tc, {bool rated, SideChoice side});

  /// The game id once someone joins the room [code], else null.
  Stream<String?> watchRoom(String code);

  /// Joins the friend's game with [code]. Returns the game id. Throws
  /// `not-found`, `self` or `room-closed`.
  Future<String> joinRoom(String code);

  /// Takes the room [code] down.
  Future<void> closeRoom(String code);

  // ---------------------------------------------------------- leaderboard

  Future<List<PlayerProfile>> leaderboard({int limit = 50});

  // -------------------------------------------------------- notifications

  /// Stores this device's push token so the server can notify the player.
  Future<void> saveDeviceToken(String token, {String? locale});
  Future<void> removeDeviceToken(String token);
}

/// A backend that does nothing: used when Firebase is not configured.
class OfflineOnlineService extends OnlineService {
  static Never _no() => throw const OnlineException('unavailable');

  @override
  bool get isAvailable => false;
  @override
  OnlineUser? get user => null;
  @override
  PlayerProfile? get profile => null;
  @override
  Duration get serverTimeOffset => Duration.zero;

  @override
  Future<void> signInWithEmail(String email, String password) async => _no();
  @override
  Future<void> signUpWithEmail(String n, String e, String p) async => _no();
  @override
  Future<void> sendPasswordReset(String email) async => _no();
  @override
  Future<void> signInWithGoogle() async => _no();
  @override
  Future<void> signInWithApple() async => _no();
  @override
  Future<void> signInWithPhone(String phone, String password) async => _no();
  @override
  Future<void> signUpWithPhone(String n, String phone, String p) async => _no();
  @override
  Future<void> signOut() async {}
  @override
  Future<void> updateDisplayName(String name) async => _no();
  @override
  Future<void> deleteAccount() async => _no();
  @override
  Future<SyncedProgress?> loadProgress() async => null;
  @override
  Future<SyncedProgress> saveProgress(SyncedProgress progress) async =>
      progress;
  @override
  Future<String?> findMatch(TimeControl tc) async => _no();
  @override
  Future<void> cancelMatchmaking() async {}
  @override
  Stream<OnlineGameData?> watchGame(String gameId) => const Stream.empty();
  @override
  Stream<List<OnlineGameData>> watchMyGames() =>
      Stream.value(const <OnlineGameData>[]);
  @override
  Future<List<OnlineGameData>> recentGames({int limit = 30}) async => const [];
  @override
  Future<void> sendMove(
    OnlineGameData g,
    String uci, {
    GameResult? result,
  }) async => _no();
  @override
  Future<void> resign(OnlineGameData game) async => _no();
  @override
  Future<void> offerDraw(OnlineGameData game) async => _no();
  @override
  Future<void> answerDraw(OnlineGameData game, bool accept) async => _no();
  @override
  Future<void> claimTimeout(OnlineGameData game) async => _no();
  @override
  Future<void> abort(OnlineGameData game) async => _no();
  @override
  Future<void> applyRating(OnlineGameData game) async {}
  @override
  Stream<List<FriendInfo>> watchFriends() => Stream.value(const []);
  @override
  Stream<List<FriendRequest>> watchFriendRequests() => Stream.value(const []);
  @override
  Stream<List<FriendInfo>> watchFollowers() => Stream.value(const []);
  @override
  Stream<List<AppNotice>> watchNotifications() => Stream.value(const []);
  @override
  Future<void> markNotificationsRead(Iterable<String> ids) async {}
  @override
  Future<void> clearNotifications(Iterable<String> ids) async {}
  @override
  Future<PlayerProfile?> findPlayerByCode(String code) async => null;
  @override
  Future<PlayerProfile?> findPlayer(String query) async => null;
  @override
  Future<void> follow(PlayerProfile to) async => _no();
  @override
  Future<PlayerProfile?> getProfile(String uid) async => null;
  @override
  Future<void> sendFriendRequest(PlayerProfile to) async => _no();
  @override
  Future<void> answerFriendRequest(FriendRequest r, bool accept) async => _no();
  @override
  Future<void> removeFriend(String uid) async => _no();
  @override
  Future<String> challenge(
    String uid,
    TimeControl tc, {
    bool rated = false,
    SideChoice side = SideChoice.random,
  }) async => _no();
  @override
  Future<void> acceptChallenge(OnlineGameData game) async => _no();
  @override
  Future<void> declineChallenge(OnlineGameData game) async => _no();
  @override
  Future<String> createRoom(
    TimeControl tc, {
    bool rated = true,
    SideChoice side = SideChoice.random,
  }) async => _no();
  @override
  Stream<String?> watchRoom(String code) => Stream<String?>.value(null);
  @override
  Future<String> joinRoom(String code) async => _no();
  @override
  Future<void> closeRoom(String code) async {}
  @override
  Future<List<PlayerProfile>> leaderboard({int limit = 50}) async => const [];
  @override
  Future<void> saveDeviceToken(String token, {String? locale}) async {}
  @override
  Future<void> removeDeviceToken(String token) async {}
}

/// Makes the [OnlineService] available to the widget tree.
class OnlineScope extends InheritedNotifier<OnlineService> {
  const OnlineScope({
    super.key,
    required OnlineService service,
    required super.child,
  }) : super(notifier: service);

  static OnlineService of(BuildContext context) {
    final OnlineScope? scope = context
        .dependOnInheritedWidgetOfExactType<OnlineScope>();
    return scope?.notifier ?? _offline;
  }

  /// Reads the service without rebuilding when it changes.
  static OnlineService read(BuildContext context) {
    final OnlineScope? scope = context
        .getInheritedWidgetOfExactType<OnlineScope>();
    return scope?.notifier ?? _offline;
  }

  static final OfflineOnlineService _offline = OfflineOnlineService();
}

extension OnlineBuildContext on BuildContext {
  OnlineService get online => OnlineScope.of(this);
}
