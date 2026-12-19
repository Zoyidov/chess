/// Time each side gets in a game against the AI. [none] plays with no
/// clock at all: nobody can lose on time.
enum AiClock {
  none(0, 0),
  min5(5, 0),
  min10(10, 0),
  min15plus10(15, 10),
  min30(30, 0);

  const AiClock(this.minutes, this.incrementSeconds);

  final int minutes;
  final int incrementSeconds;

  /// The clock a game gets when nothing else was chosen.
  static const AiClock standard = AiClock.min10;

  bool get untimed => this == AiClock.none;

  /// Starting time per side; null when the game has no clock.
  Duration? get base => untimed ? null : Duration(minutes: minutes);

  /// Time added after each move.
  Duration get increment => Duration(seconds: incrementSeconds);

  /// Short label such as `10` or `15+10` (not used for [none]).
  String get shortLabel =>
      incrementSeconds == 0 ? '$minutes' : '$minutes+$incrementSeconds';
}
