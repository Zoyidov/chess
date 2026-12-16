import 'dart:math' as math;

/// Rating every new player starts with.
const int kStartRating = 1200;

/// How far one game can move a rating.
const int kEloK = 32;

/// Probability (0..1) that a player rated [rating] beats one rated [opponent].
double eloExpected(int rating, int opponent) =>
    1 / (1 + math.pow(10, (opponent - rating) / 400));

/// Rating change for each possible outcome of one game.
class EloDeltas {
  const EloDeltas({required this.win, required this.draw, required this.loss});

  factory EloDeltas.of(int rating, int opponent, {int k = kEloK}) {
    final double e = eloExpected(rating, opponent);
    return EloDeltas(
      win: (k * (1 - e)).round(),
      draw: (k * (0.5 - e)).round(),
      loss: (k * (0 - e)).round(),
    );
  }

  factory EloDeltas.fromMap(Map<String, dynamic> m) => EloDeltas(
    win: (m['win'] as num).toInt(),
    draw: (m['draw'] as num).toInt(),
    loss: (m['loss'] as num).toInt(),
  );

  final int win;
  final int draw;
  final int loss;

  Map<String, int> toMap() => {'win': win, 'draw': draw, 'loss': loss};

  int forOutcome(PlayerOutcome o) => switch (o) {
    PlayerOutcome.win => win,
    PlayerOutcome.draw => draw,
    PlayerOutcome.loss => loss,
  };
}

enum PlayerOutcome { win, draw, loss }
