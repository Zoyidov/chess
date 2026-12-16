import 'package:flutter/material.dart';

import '../chess/chess_game.dart';
import '../online/elo.dart';
import '../online/online_models.dart';
import '../online/online_service.dart';
import '../state/app_settings.dart';
import 'game_history.dart';
import 'game_record.dart';
import 'openings.dart';

/// Rating tiers named after the pieces; [kRankThresholds][i] starts tier i+1.
const List<int> kRankThresholds = <int>[1000, 1200, 1400, 1600, 1800];

ChessPieceType rankPiece(int tier) => switch (tier) {
  0 => ChessPieceType.pawn,
  1 => ChessPieceType.knight,
  2 => ChessPieceType.bishop,
  3 => ChessPieceType.rook,
  4 => ChessPieceType.queen,
  _ => ChessPieceType.king,
};

int rankTier(int rating) {
  int t = 0;
  for (final int th in kRankThresholds) {
    if (rating >= th) t++;
  }
  return t;
}

/// Rating at which the next tier starts, or null at the top tier.
int? nextRankAt(int rating) {
  final int t = rankTier(rating);
  return t < kRankThresholds.length ? kRankThresholds[t] : null;
}

/// Start of the current tier.
int rankStart(int rating) {
  final int t = rankTier(rating);
  return t == 0 ? 0 : kRankThresholds[t - 1];
}

/// One achievement and whether the player has it.
class Achievement {
  const Achievement(this.id, this.icon, this.category, this.earned);

  final String id;
  final IconData icon;

  /// 0 games, 1 puzzles, 2 learning.
  final int category;
  final bool earned;
}

/// Opening statistics for the player.
class OpeningStat {
  const OpeningStat(this.name, this.games, this.wins);

  final String name;
  final int games;
  final int wins;

  int get winRate => games == 0 ? 0 : (wins * 100 / games).round();
}

/// Statistics worked out from the real game history and progress.
class PlayerStats {
  PlayerStats._({
    required this.games,
    required this.decided,
    required this.profile,
    required this.puzzlesSolved,
    required this.puzzleRating,
    required this.lessonsDone,
    required this.lessonXp,
  });

  /// Builds the stats for the current player.
  factory PlayerStats.from({
    required List<GameRecord> games,
    PlayerProfile? profile,
    int puzzlesSolved = 0,
    int puzzleRating = 1200,
    int lessonsDone = 0,
    int lessonXp = 0,
  }) => PlayerStats._(
    games: games,
    decided: games.where((g) => g.myOutcome != null).toList(),
    profile: profile,
    puzzlesSolved: puzzlesSolved,
    puzzleRating: puzzleRating,
    lessonsDone: lessonsDone,
    lessonXp: lessonXp,
  );

  /// Stats for the player using the app right now.
  static PlayerStats of(BuildContext context) {
    final GameHistory h = GameHistoryScope.of(context);
    final OnlineService online = OnlineScope.of(context);
    final AppSettingsController s = AppSettingsScope.of(context);
    return PlayerStats.from(
      games: h.games,
      profile: online.profile,
      puzzlesSolved: s.puzzlesSolved,
      puzzleRating: s.puzzleRating,
      lessonsDone: s.completedLessons.length,
      lessonXp: s.lessonXp,
    );
  }

  /// All finished games, newest first.
  final List<GameRecord> games;

  /// Games with a result for the player (not pass and play), newest first.
  final List<GameRecord> decided;
  final PlayerProfile? profile;
  final int puzzlesSolved;
  final int puzzleRating;
  final int lessonsDone;
  final int lessonXp;

  int get gamesPlayed => games.length;
  int _count(PlayerOutcome o) => decided.where((g) => g.myOutcome == o).length;
  int get wins => _count(PlayerOutcome.win);
  int get losses => _count(PlayerOutcome.loss);
  int get draws => _count(PlayerOutcome.draw);

  /// Percent of decided games won (0 when there are none).
  int get winRate =>
      decided.isEmpty ? 0 : (wins * 100 / decided.length).round();
  int percentOf(int n) =>
      decided.isEmpty ? 0 : (n * 100 / decided.length).round();

  /// Online rating, or null for a guest.
  int? get rating => profile?.rating;

  /// Online games that changed the rating, oldest first.
  List<GameRecord> get _rated =>
      games
          .where((g) => g.ratingBefore != null && g.ratingChange != null)
          .toList()
        ..sort((a, b) => a.playedAt.compareTo(b.playedAt));

  /// Rating after each rated game, oldest first, ending at the current
  /// rating. Empty for guests.
  List<int> ratingSeries({DateTime? since}) {
    final int? now = rating;
    if (now == null) return const <int>[];
    final List<GameRecord> rated = _rated
        .where((g) => since == null || !g.playedAt.isBefore(since))
        .toList();
    if (rated.isEmpty) return <int>[now];
    final List<int> out = <int>[rated.first.ratingBefore!];
    for (final GameRecord g in rated) {
      out.add(g.ratingBefore! + g.ratingChange!);
    }
    if (out.last != now) out.add(now);
    return out;
  }

  /// Rating change over the games played since [since].
  int ratingChangeSince(DateTime since) {
    int sum = 0;
    for (final GameRecord g in _rated) {
      if (!g.playedAt.isBefore(since)) sum += g.ratingChange!;
    }
    return sum;
  }

  int? get bestRating {
    final List<int> s = ratingSeries();
    if (s.isEmpty) return null;
    return s.reduce((a, b) => a > b ? a : b);
  }

  /// Wins in a row up to the latest game.
  int get currentStreak {
    int n = 0;
    for (final GameRecord g in decided) {
      if (g.myOutcome != PlayerOutcome.win) break;
      n++;
    }
    return n;
  }

  int get bestStreak {
    int best = 0;
    int run = 0;
    for (final GameRecord g in decided.reversed) {
      run = g.myOutcome == PlayerOutcome.win ? run + 1 : 0;
      if (run > best) best = run;
    }
    return best;
  }

  /// Most played opening (from the player's own games), or null.
  OpeningStat? get favoriteOpening {
    final List<OpeningStat> all = openings;
    return all.isEmpty ? null : all.first;
  }

  /// Openings by games played, most first.
  List<OpeningStat> get openings {
    final Map<String, (int, int)> m = <String, (int, int)>{};
    for (final GameRecord g in decided) {
      final String? name = openingName(g.moves);
      if (name == null) continue;
      final (int n, int w) = m[name] ?? (0, 0);
      m[name] = (n + 1, w + (g.myOutcome == PlayerOutcome.win ? 1 : 0));
    }
    final List<OpeningStat> out = <OpeningStat>[
      for (final MapEntry<String, (int, int)> e in m.entries)
        OpeningStat(e.key, e.value.$1, e.value.$2),
    ]..sort((a, b) => b.games.compareTo(a.games));
    return out;
  }

  /// (games, wins, draws, losses) as [side].
  (int, int, int, int) asSide(PieceSide side) {
    final List<GameRecord> l = decided.where((g) => g.mySide == side).toList();
    int c(PlayerOutcome o) => l.where((g) => g.myOutcome == o).length;
    return (
      l.length,
      c(PlayerOutcome.win),
      c(PlayerOutcome.draw),
      c(PlayerOutcome.loss),
    );
  }

  /// Games by how they ended, most common first.
  List<(GameEndReason, int)> get endings {
    final Map<GameEndReason, int> m = <GameEndReason, int>{};
    for (final GameRecord g in games) {
      m[g.reason] = (m[g.reason] ?? 0) + 1;
    }
    return m.entries.map((e) => (e.key, e.value)).toList()
      ..sort((a, b) => b.$2.compareTo(a.$2));
  }

  /// Average full moves per game.
  int get averageMoves => games.isEmpty
      ? 0
      : (games.fold<int>(0, (s, g) => s + g.fullMoves) / games.length).round();

  /// Games per kind: (kind, games, wins).
  List<(GameKind, int, int)> get byKind => <(GameKind, int, int)>[
    for (final GameKind k in GameKind.values)
      if (games.any((g) => g.kind == k))
        (
          k,
          games.where((g) => g.kind == k).length,
          games
              .where((g) => g.kind == k && g.myOutcome == PlayerOutcome.win)
              .length,
        ),
  ];

  /// Opponents by games played: (name, rating, games, wins, losses, draws).
  List<(String, int?, int, int, int, int)> get opponents {
    final Map<String, List<GameRecord>> m = <String, List<GameRecord>>{};
    for (final GameRecord g in decided) {
      m.putIfAbsent(g.opponentName, () => <GameRecord>[]).add(g);
    }
    final List<(String, int?, int, int, int, int)> out = [
      for (final MapEntry<String, List<GameRecord>> e in m.entries)
        (
          e.key,
          e.value.first.opponentRating,
          e.value.length,
          e.value.where((g) => g.myOutcome == PlayerOutcome.win).length,
          e.value.where((g) => g.myOutcome == PlayerOutcome.loss).length,
          e.value.where((g) => g.myOutcome == PlayerOutcome.draw).length,
        ),
    ]..sort((a, b) => b.$3.compareTo(a.$3));
    return out;
  }

  List<Achievement> get achievements {
    bool won(bool Function(GameRecord) f) =>
        decided.any((g) => g.myOutcome == PlayerOutcome.win && f(g));
    const Set<String> strongAi = <String>{'hard', 'expert', 'grandmaster'};
    return <Achievement>[
      Achievement('first_game', Icons.flag_outlined, 0, gamesPlayed >= 1),
      Achievement('first_win', Icons.emoji_events, 0, wins >= 1),
      Achievement('streak_3', Icons.local_fire_department, 0, bestStreak >= 3),
      Achievement('streak_5', Icons.bolt, 0, bestStreak >= 5),
      Achievement('games_10', Icons.grid_view, 0, gamesPlayed >= 10),
      Achievement('games_50', Icons.workspace_premium, 0, gamesPlayed >= 50),
      Achievement(
        'checkmate',
        Icons.close,
        0,
        won((g) => g.reason == GameEndReason.checkmate),
      ),
      Achievement(
        'beat_hard',
        Icons.smart_toy_outlined,
        0,
        won((g) => g.kind == GameKind.ai && strongAi.contains(g.aiLevel)),
      ),
      Achievement(
        'online_win',
        Icons.language,
        0,
        won((g) => g.kind == GameKind.online),
      ),
      Achievement(
        'rating_1400',
        Icons.star_border,
        0,
        (bestRating ?? 0) >= 1400,
      ),
      Achievement('puzzles_1', Icons.extension, 1, puzzlesSolved >= 1),
      Achievement(
        'puzzles_10',
        Icons.extension_outlined,
        1,
        puzzlesSolved >= 10,
      ),
      Achievement('puzzles_50', Icons.psychology, 1, puzzlesSolved >= 50),
      Achievement('puzzle_1500', Icons.lightbulb, 1, puzzleRating >= 1500),
      Achievement('lesson_1', Icons.menu_book_outlined, 2, lessonsDone >= 1),
      Achievement('lessons_5', Icons.school_outlined, 2, lessonsDone >= 5),
      Achievement('xp_500', Icons.trending_up, 2, lessonXp >= 500),
    ];
  }
}
