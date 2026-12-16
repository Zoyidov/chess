import '../chess/chess_game.dart';
import '../online/elo.dart';
import '../online/online_models.dart';

/// Where a finished game was played.
enum GameKind { ai, local, online }

/// One finished game, from this device (AI, pass and play) or from the
/// player's online account.
class GameRecord {
  const GameRecord({
    required this.id,
    required this.kind,
    required this.playedAt,
    required this.moves,
    required this.outcome,
    required this.reason,
    required this.opponentName,
    this.mySide,
    this.myOutcome,
    this.opponentRating,
    this.ratingBefore,
    this.ratingChange,
    this.aiLevel,
    this.onlineGameId,
  });

  final String id;
  final GameKind kind;
  final DateTime playedAt;

  /// Moves in UCI.
  final List<String> moves;
  final GameOutcome outcome;
  final GameEndReason reason;

  /// The other player (AI level name, "White/Black" or the online opponent).
  final String opponentName;

  /// The side of the player on this device; null for pass and play.
  final PieceSide? mySide;

  /// Win, draw or loss for the player; null for pass and play.
  final PlayerOutcome? myOutcome;
  final int? opponentRating;

  /// The player's online rating before the game (rated games).
  final int? ratingBefore;
  final int? ratingChange;

  /// `AiDifficultyLevel.name` for games against the AI.
  final String? aiLevel;
  final String? onlineGameId;

  GameResult get result => GameResult(outcome, reason);

  /// Full moves (a move by each side counts once).
  int get fullMoves => (moves.length + 1) ~/ 2;

  ChessGame replay() {
    final ChessGame g = ChessGame();
    for (final String m in moves) {
      if (g.isOver || g.playText(m) == null) break;
    }
    return g;
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'kind': kind.name,
    'at': playedAt.millisecondsSinceEpoch,
    'moves': moves,
    'outcome': outcome.name,
    'reason': reason.name,
    'opp': opponentName,
    if (mySide != null) 'side': mySide!.name,
    if (myOutcome != null) 'my': myOutcome!.name,
    if (opponentRating != null) 'oppRating': opponentRating,
    if (ratingBefore != null) 'ratingBefore': ratingBefore,
    if (ratingChange != null) 'delta': ratingChange,
    if (aiLevel != null) 'ai': aiLevel,
    if (onlineGameId != null) 'gameId': onlineGameId,
  };

  static T? _enum<T extends Enum>(List<T> values, Object? name) =>
      values.where((v) => v.name == name).firstOrNull;

  /// Null when [m] is not a readable record.
  static GameRecord? fromJson(Map<String, dynamic> m) {
    final GameKind? kind = _enum(GameKind.values, m['kind']);
    final GameOutcome? outcome = _enum(GameOutcome.values, m['outcome']);
    final GameEndReason? reason = _enum(GameEndReason.values, m['reason']);
    final Object? at = m['at'];
    if (kind == null || outcome == null || reason == null || at is! num) {
      return null;
    }
    return GameRecord(
      id: '${m['id'] ?? at}',
      kind: kind,
      playedAt: DateTime.fromMillisecondsSinceEpoch(at.toInt()),
      moves: <String>[
        for (final Object? e in (m['moves'] as List?) ?? const []) '$e',
      ],
      outcome: outcome,
      reason: reason,
      opponentName: '${m['opp'] ?? ''}',
      mySide: _enum(PieceSide.values, m['side']),
      myOutcome: _enum(PlayerOutcome.values, m['my']),
      opponentRating: (m['oppRating'] as num?)?.toInt(),
      ratingBefore: (m['ratingBefore'] as num?)?.toInt(),
      ratingChange: (m['delta'] as num?)?.toInt(),
      aiLevel: m['ai'] as String?,
      onlineGameId: m['gameId'] as String?,
    );
  }

  /// A finished online game seen by [uid]; null if it isn't finished.
  static GameRecord? fromOnline(OnlineGameData g, String uid) {
    final GameResult? r = g.gameResult;
    final PieceSide? side = g.sideOf(uid);
    if (r == null || side == null) return null;
    final PieceSide opp = side.opposite;
    return GameRecord(
      id: 'online-${g.id}',
      kind: GameKind.online,
      playedAt: g.finishedAt ?? g.lastMoveAt ?? g.createdAt ?? DateTime.now(),
      moves: g.moves,
      outcome: r.outcome,
      reason: r.reason,
      opponentName: g.nameOf(opp),
      mySide: side,
      myOutcome: g.outcomeFor(uid),
      opponentRating: g.ratingOf(opp),
      ratingBefore: g.rated ? g.ratingOf(side) : null,
      ratingChange: g.rated ? g.ratingChangeFor(uid) : null,
      onlineGameId: g.id,
    );
  }
}

/// Win, draw or loss for [side] in [result].
PlayerOutcome outcomeForSide(GameResult result, PieceSide side) {
  final PieceSide? w = result.winner;
  if (w == null) return PlayerOutcome.draw;
  return w == side ? PlayerOutcome.win : PlayerOutcome.loss;
}
