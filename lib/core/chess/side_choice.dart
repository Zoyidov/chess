import 'dart:math' as math;

import 'piece.dart';

/// The colour a player asks for before a game.
enum SideChoice {
  white,
  black,
  random;

  /// The side this choice gives, drawing one for [random].
  PieceSide resolve([math.Random? rng]) => switch (this) {
    SideChoice.white => PieceSide.white,
    SideChoice.black => PieceSide.black,
    SideChoice.random =>
      (rng ?? math.Random()).nextBool() ? PieceSide.white : PieceSide.black,
  };

  static SideChoice parse(Object? name) =>
      SideChoice.values.where((s) => s.name == name).firstOrNull ??
      SideChoice.random;
}
