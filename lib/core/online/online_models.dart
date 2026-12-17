/// Data that lives on the server: players, online games, friends.
library;

import '../chess/chess_game.dart';
import 'elo.dart';

/// Converts what a backend returns for a time (DateTime, Firestore
/// Timestamp, epoch millis) into a [DateTime].
typedef DateReader = DateTime? Function(Object? value);

DateTime? defaultDateReader(Object? v) {
  if (v == null) return null;
  if (v is DateTime) return v;
  if (v is int) return DateTime.fromMillisecondsSinceEpoch(v);
  // Firestore Timestamp has toDate(); avoid importing it here.
  try {
    return (v as dynamic).toDate() as DateTime;
  } catch (_) {
    return null;
  }
}

/// A clock setting such as 10+0 (minutes + increment seconds).
class TimeControl {
  const TimeControl(this.minutes, [this.incrementSeconds = 0]);

  final int minutes;
  final int incrementSeconds;

  int get baseMs => minutes * 60 * 1000;
  int get incMs => incrementSeconds * 1000;
  String get key => '$minutes+$incrementSeconds';

  static TimeControl fromMs(int baseMs, int incMs) =>
      TimeControl(baseMs ~/ 60000, incMs ~/ 1000);

  static const List<TimeControl> presets = <TimeControl>[
    TimeControl(1),
    TimeControl(3),
    TimeControl(3, 2),
    TimeControl(5),
    TimeControl(10),
    TimeControl(15, 10),
    TimeControl(30),
  ];

  @override
  bool operator ==(Object other) =>
      other is TimeControl &&
      other.minutes == minutes &&
      other.incrementSeconds == incrementSeconds;

  @override
  int get hashCode => Object.hash(minutes, incrementSeconds);

  @override
  String toString() => key;
}

/// The signed-in account.
class OnlineUser {
  const OnlineUser({
    required this.uid,
    this.displayName,
    this.email,
    this.phone,
    this.photoUrl,
  });

  final String uid;
  final String? displayName;
  final String? email;
  final String? phone;
  final String? photoUrl;
}

/// A player's public profile (users/{uid}).
class PlayerProfile {
  const PlayerProfile({
    required this.uid,
    required this.displayName,
    this.rating = kStartRating,
    this.gamesPlayed = 0,
    this.wins = 0,
    this.losses = 0,
    this.draws = 0,
    this.friendCode = '',
    this.photoUrl,
    this.lastSeen,
    this.helpReady = false,
  });

  factory PlayerProfile.fromMap(
    String uid,
    Map<String, dynamic> m, {
    DateReader readDate = defaultDateReader,
  }) => PlayerProfile(
    uid: uid,
    displayName: (m['displayName'] as String?) ?? 'Player',
    rating: (m['rating'] as num?)?.toInt() ?? kStartRating,
    gamesPlayed: (m['gamesPlayed'] as num?)?.toInt() ?? 0,
    wins: (m['wins'] as num?)?.toInt() ?? 0,
    losses: (m['losses'] as num?)?.toInt() ?? 0,
    draws: (m['draws'] as num?)?.toInt() ?? 0,
    friendCode: (m['friendCode'] as String?) ?? '',
    photoUrl: m['photoUrl'] as String?,
    lastSeen: readDate(m['lastSeen']),
    helpReady: m['helpReady'] == true,
  );

  final String uid;
  final String displayName;
  final int rating;
  final int gamesPlayed;
  final int wins;
  final int losses;
  final int draws;

  /// Short code other players type to add this player as a friend.
  final String friendCode;
  final String? photoUrl;
  final DateTime? lastSeen;

  /// Plays with a version that offers the best move in rated games.
  final bool helpReady;

  String get initials {
    final String t = displayName.trim();
    return t.isEmpty ? '?' : t.characters.first.toUpperCase();
  }

  /// Win share in percent, 0 when no games were played.
  int get winRate => gamesPlayed == 0 ? 0 : (wins * 100 / gamesPlayed).round();

  bool isOnline(DateTime now) =>
      lastSeen != null && now.difference(lastSeen!).inMinutes < 3;
}

extension on String {
  Iterable<String> get characters => runes.map(String.fromCharCode);
}

/// Lessons, XP and puzzle progress kept per account (users/{uid}/private/progress).
class SyncedProgress {
  const SyncedProgress({
    this.lessonXp = 0,
    this.completedLessons = const <String>{},
    this.puzzleRating = 1201,
    this.puzzlesSolved = 0,
    this.puzzleIndex = 0,
  });

  factory SyncedProgress.fromMap(Map<String, dynamic> m) => SyncedProgress(
    lessonXp: (m['lessonXp'] as num?)?.toInt() ?? 0,
    completedLessons: <String>{
      for (final Object? e in (m['completedLessons'] as List?) ?? const [])
        if (e is String) e,
    },
    puzzleRating: (m['puzzleRating'] as num?)?.toInt() ?? 1201,
    puzzlesSolved: (m['puzzlesSolved'] as num?)?.toInt() ?? 0,
    puzzleIndex: (m['puzzleIndex'] as num?)?.toInt() ?? 0,
  );

  final int lessonXp;
  final Set<String> completedLessons;
  final int puzzleRating;
  final int puzzlesSolved;
  final int puzzleIndex;

  Map<String, dynamic> toMap() => <String, dynamic>{
    'lessonXp': lessonXp,
    'completedLessons': completedLessons.toList()..sort(),
    'puzzleRating': puzzleRating,
    'puzzlesSolved': puzzlesSolved,
    'puzzleIndex': puzzleIndex,
  };

  /// Keeps the furthest progress of both, so nothing is lost when a
  /// device that played offline signs in.
  SyncedProgress merge(SyncedProgress o) {
    final bool oMorePuzzles = o.puzzlesSolved > puzzlesSolved;
    return SyncedProgress(
      lessonXp: lessonXp > o.lessonXp ? lessonXp : o.lessonXp,
      completedLessons: <String>{...completedLessons, ...o.completedLessons},
      puzzleRating: oMorePuzzles ? o.puzzleRating : puzzleRating,
      puzzlesSolved: oMorePuzzles ? o.puzzlesSolved : puzzlesSolved,
      puzzleIndex: puzzleIndex > o.puzzleIndex ? puzzleIndex : o.puzzleIndex,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SyncedProgress &&
      other.lessonXp == lessonXp &&
      other.puzzleRating == puzzleRating &&
      other.puzzlesSolved == puzzlesSolved &&
      other.puzzleIndex == puzzleIndex &&
      other.completedLessons.length == completedLessons.length &&
      other.completedLessons.containsAll(completedLessons);

  @override
  int get hashCode => Object.hash(
    lessonXp,
    puzzleRating,
    puzzlesSolved,
    puzzleIndex,
    completedLessons.length,
  );
}

enum OnlineGameStatus { pending, active, finished, aborted, declined }

/// Why a game ended, as stored on the server.
const Map<GameEndReason, String> kReasonCodes = <GameEndReason, String>{
  GameEndReason.checkmate: 'checkmate',
  GameEndReason.stalemate: 'stalemate',
  GameEndReason.fiftyMoveRule: 'fiftyMove',
  GameEndReason.threefoldRepetition: 'threefold',
  GameEndReason.insufficientMaterial: 'insufficient',
  GameEndReason.timeout: 'timeout',
  GameEndReason.resignation: 'resignation',
  GameEndReason.agreement: 'agreement',
};

GameEndReason? reasonFromCode(String? code) {
  for (final MapEntry<GameEndReason, String> e in kReasonCodes.entries) {
    if (e.value == code) return e.key;
  }
  return null;
}

/// One online game (games/{id}).
class OnlineGameData {
  const OnlineGameData({
    required this.id,
    required this.white,
    required this.black,
    required this.whiteName,
    required this.blackName,
    required this.whiteRating,
    required this.blackRating,
    required this.baseMs,
    required this.incMs,
    required this.status,
    required this.createdBy,
    this.invitee,
    this.moves = const <String>[],
    required this.whiteMs,
    required this.blackMs,
    this.lastMoveAt,
    this.drawOffer,
    this.result,
    this.reason,
    this.winner,
    this.rated = true,
    this.help = false,
    this.whiteDeltas = const EloDeltas(win: 0, draw: 0, loss: 0),
    this.blackDeltas = const EloDeltas(win: 0, draw: 0, loss: 0),
    this.whiteRatingDone = false,
    this.blackRatingDone = false,
    this.createdAt,
    this.finishedAt,
  });

  factory OnlineGameData.fromMap(
    String id,
    Map<String, dynamic> m, {
    DateReader readDate = defaultDateReader,
  }) {
    final Map<String, dynamic> deltas =
        (m['deltas'] as Map?)?.cast<String, dynamic>() ?? const {};
    final Map<String, dynamic> done =
        (m['ratingDone'] as Map?)?.cast<String, dynamic>() ?? const {};
    EloDeltas d(String k) => deltas[k] is Map
        ? EloDeltas.fromMap((deltas[k] as Map).cast<String, dynamic>())
        : const EloDeltas(win: 0, draw: 0, loss: 0);
    return OnlineGameData(
      id: id,
      white: m['white'] as String,
      black: m['black'] as String,
      whiteName: (m['whiteName'] as String?) ?? 'White',
      blackName: (m['blackName'] as String?) ?? 'Black',
      whiteRating: (m['whiteRating'] as num?)?.toInt() ?? kStartRating,
      blackRating: (m['blackRating'] as num?)?.toInt() ?? kStartRating,
      baseMs: (m['baseMs'] as num).toInt(),
      incMs: (m['incMs'] as num?)?.toInt() ?? 0,
      status: OnlineGameStatus.values.firstWhere(
        (s) => s.name == m['status'],
        orElse: () => OnlineGameStatus.aborted,
      ),
      createdBy: (m['createdBy'] as String?) ?? m['white'] as String,
      invitee: m['invitee'] as String?,
      moves: <String>[
        for (final Object? e in (m['moves'] as List?) ?? const [])
          if (e is String) e,
      ],
      whiteMs: (m['whiteMs'] as num?)?.toInt() ?? 0,
      blackMs: (m['blackMs'] as num?)?.toInt() ?? 0,
      lastMoveAt: readDate(m['lastMoveAt']),
      drawOffer: m['drawOffer'] as String?,
      result: m['result'] as String?,
      reason: m['reason'] as String?,
      winner: m['winner'] as String?,
      rated: (m['rated'] as bool?) ?? false,
      help: m['help'] == true,
      whiteDeltas: d('white'),
      blackDeltas: d('black'),
      whiteRatingDone: (done['white'] as bool?) ?? false,
      blackRatingDone: (done['black'] as bool?) ?? false,
      createdAt: readDate(m['createdAt']),
      finishedAt: readDate(m['finishedAt']),
    );
  }

  final String id;
  final String white;
  final String black;
  final String whiteName;
  final String blackName;
  final int whiteRating;
  final int blackRating;
  final int baseMs;
  final int incMs;
  final OnlineGameStatus status;
  final String createdBy;

  /// Set on a challenge sent to a friend: the player who has to accept.
  final String? invitee;

  /// Moves in UCI, e.g. `e2e4`, `e7e8q`.
  final List<String> moves;

  /// Time left at [lastMoveAt] for each side, in milliseconds.
  final int whiteMs;
  final int blackMs;

  /// When the clock of the side to move started (server time).
  final DateTime? lastMoveAt;

  /// uid of the player offering a draw.
  final String? drawOffer;

  /// `1-0`, `0-1`, `1/2-1/2`.
  final String? result;
  final String? reason;
  final String? winner;
  final bool rated;

  /// Rated game in which both players may ask for the best move. Set when
  /// the game is made, and only if both have a version that offers it.
  final bool help;
  final EloDeltas whiteDeltas;
  final EloDeltas blackDeltas;
  final bool whiteRatingDone;
  final bool blackRatingDone;
  final DateTime? createdAt;
  final DateTime? finishedAt;

  List<String> get players => <String>[white, black];
  int get ply => moves.length;
  PieceSide get turn => ply.isEven ? PieceSide.white : PieceSide.black;
  String get uidToMove => uidOf(turn);
  TimeControl get timeControl => TimeControl.fromMs(baseMs, incMs);
  bool get isActive => status == OnlineGameStatus.active;
  bool get isOver =>
      status == OnlineGameStatus.finished ||
      status == OnlineGameStatus.aborted ||
      status == OnlineGameStatus.declined;

  String uidOf(PieceSide side) => side == PieceSide.white ? white : black;
  String nameOf(PieceSide side) =>
      side == PieceSide.white ? whiteName : blackName;
  int ratingOf(PieceSide side) =>
      side == PieceSide.white ? whiteRating : blackRating;
  int msOf(PieceSide side) => side == PieceSide.white ? whiteMs : blackMs;
  EloDeltas deltasOf(PieceSide side) =>
      side == PieceSide.white ? whiteDeltas : blackDeltas;
  bool ratingDoneFor(PieceSide side) =>
      side == PieceSide.white ? whiteRatingDone : blackRatingDone;

  PieceSide? sideOf(String uid) =>
      uid == white ? PieceSide.white : (uid == black ? PieceSide.black : null);

  String opponentOf(String uid) => uid == white ? black : white;

  /// Outcome for the player [uid] once the game is finished.
  PlayerOutcome? outcomeFor(String uid) {
    if (status != OnlineGameStatus.finished || result == null) return null;
    if (result == '1/2-1/2') return PlayerOutcome.draw;
    return winner == uid ? PlayerOutcome.win : PlayerOutcome.loss;
  }

  /// Rating change for [uid], once the game is finished and rated.
  int? ratingChangeFor(String uid) {
    final PlayerOutcome? o = outcomeFor(uid);
    final PieceSide? side = sideOf(uid);
    if (o == null || side == null || !rated) return null;
    return deltasOf(side).forOutcome(o);
  }

  GameResult? get gameResult {
    final GameEndReason? r = reasonFromCode(reason);
    if (status != OnlineGameStatus.finished || r == null) return null;
    return switch (result) {
      '1-0' => GameResult(GameOutcome.whiteWins, r),
      '0-1' => GameResult(GameOutcome.blackWins, r),
      '1/2-1/2' => GameResult(GameOutcome.draw, r),
      _ => null,
    };
  }

  /// Remaining time for [side] at [serverNow].
  Duration timeLeft(PieceSide side, DateTime serverNow) {
    int ms = msOf(side);
    if (isActive && side == turn && lastMoveAt != null) {
      ms -= serverNow.difference(lastMoveAt!).inMilliseconds;
    }
    return Duration(milliseconds: ms < 0 ? 0 : ms);
  }

  /// Rebuilds the game from the move list. Stops at the first move that
  /// is not legal and returns how many moves were valid.
  (ChessGame, int) replay() {
    final ChessGame g = ChessGame();
    int ok = 0;
    for (final String uci in moves) {
      if (g.isOver || g.playText(uci) == null) break;
      ok++;
    }
    return (g, ok);
  }
}

class FriendInfo {
  const FriendInfo({required this.uid, required this.name, this.since});

  final String uid;
  final String name;
  final DateTime? since;
}

/// users/{uid}/notifications/{id}: a push the server sent, kept for the
/// list in the app. [text] holds the title and body in uz, ru and en.
class AppNotice {
  const AppNotice({
    required this.id,
    required this.type,
    required this.text,
    this.gameId,
    this.from,
    this.createdAt,
    this.read = false,
  });

  factory AppNotice.fromMap(
    String id,
    Map<String, dynamic> m, {
    DateReader readDate = defaultDateReader,
  }) {
    final Map<String, ({String title, String body})> text = {};
    final Object? raw = m['text'];
    if (raw is Map) {
      raw.forEach((k, v) {
        if (v is Map) {
          text['$k'] = (
            title: '${v['title'] ?? ''}',
            body: '${v['body'] ?? ''}',
          );
        }
      });
    }
    return AppNotice(
      id: id,
      type: (m['type'] as String?) ?? '',
      text: text,
      gameId: m['gameId'] as String?,
      from: m['from'] as String?,
      createdAt: readDate(m['createdAt']),
      read: m['read'] == true,
    );
  }

  /// invite, turn, gameOver, friendRequest, friendAccepted or follow.
  final String type;
  final String id;
  final Map<String, ({String title, String body})> text;
  final String? gameId;

  /// The player who caused it, when known.
  final String? from;
  final DateTime? createdAt;
  final bool read;

  /// Title and body in [locale], else English, else any.
  ({String title, String body}) textIn(String locale) =>
      text[locale] ??
      text['en'] ??
      (text.isEmpty ? (title: '', body: '') : text.values.first);
}

/// friendRequests/{from}_{to}
class FriendRequest {
  const FriendRequest({
    required this.from,
    required this.to,
    required this.fromName,
    required this.toName,
    this.createdAt,
  });

  factory FriendRequest.fromMap(
    Map<String, dynamic> m, {
    DateReader readDate = defaultDateReader,
  }) => FriendRequest(
    from: m['from'] as String,
    to: m['to'] as String,
    fromName: (m['fromName'] as String?) ?? '',
    toName: (m['toName'] as String?) ?? '',
    createdAt: readDate(m['createdAt']),
  );

  final String from;
  final String to;
  final String fromName;
  final String toName;
  final DateTime? createdAt;

  String get id => requestId(from, to);

  static String requestId(String from, String to) => '${from}_$to';
}
