/// The writes each online action makes on games/{id}. Shared by the
/// Firestore backend and the in-memory one used in tests, and mirrored by
/// firestore.rules, so all three agree on what a legal update is.
library;

import 'dart:math' as math;

import '../chess/chess_game.dart';
import '../chess/side_choice.dart';
import 'elo.dart';
import 'online_models.dart';

/// Placeholder a backend replaces with its own server time.
class ServerTime {
  const ServerTime._();
}

const ServerTime kServerTime = ServerTime._();

/// Extra milliseconds the rules allow a mover to claim, to cover network
/// delay between reading the clock and the write reaching the server.
const int kClockGraceMs = 3000;

/// Testing aid: both players of a rated game may ask for the best move.
/// Set to false for the store release.
const bool kRatedHelp = true;

/// How long a player holds the status line of a rated game for the hint.
const Duration kRatedHelpHold = Duration(seconds: 3);

/// Data for a new game between [white] and [black].
Map<String, dynamic> newGameData({
  required PlayerProfile white,
  required PlayerProfile black,
  required TimeControl tc,
  required String createdBy,
  required bool rated,
  String? invitee,
  String? room,
}) {
  return <String, dynamic>{
    if (room != null) 'room': room,
    if (kRatedHelp && rated) 'help': true,
    'white': white.uid,
    'black': black.uid,
    'players': <String>[white.uid, black.uid],
    'whiteName': white.displayName,
    'blackName': black.displayName,
    'whiteRating': white.rating,
    'blackRating': black.rating,
    'baseMs': tc.baseMs,
    'incMs': tc.incMs,
    'tcKey': tc.key,
    'status': invitee == null
        ? OnlineGameStatus.active.name
        : OnlineGameStatus.pending.name,
    'createdBy': createdBy,
    'invitee': invitee,
    'moves': <String>[],
    'whiteMs': tc.baseMs,
    'blackMs': tc.baseMs,
    'lastMoveAt': kServerTime,
    'drawOffer': null,
    'result': null,
    'reason': null,
    'winner': null,
    'rated': rated,
    'deltas': <String, dynamic>{
      'white': EloDeltas.of(white.rating, black.rating).toMap(),
      'black': EloDeltas.of(black.rating, white.rating).toMap(),
    },
    'ratingDone': <String, bool>{'white': false, 'black': false},
    'createdAt': kServerTime,
    'finishedAt': null,
  };
}

/// Picks colours at random.
(PlayerProfile white, PlayerProfile black) assignColors(
  PlayerProfile a,
  PlayerProfile b, [
  math.Random? random,
]) => (random ?? math.Random()).nextBool() ? (a, b) : (b, a);

/// Colours for a game where [me] asked for [side] against [other].
(PlayerProfile white, PlayerProfile black) colorsFor(
  PlayerProfile me,
  PlayerProfile other,
  SideChoice side, [
  math.Random? random,
]) => side.resolve(random) == PieceSide.white ? (me, other) : (other, me);

Map<String, dynamic> _finish(
  OnlineGameData g, {
  required String? winner,
  required GameEndReason reason,
}) => <String, dynamic>{
  'status': OnlineGameStatus.finished.name,
  'result': winner == null ? '1/2-1/2' : (winner == g.white ? '1-0' : '0-1'),
  'winner': winner,
  'reason': kReasonCodes[reason],
  'drawOffer': null,
  'finishedAt': kServerTime,
};

/// A move by the side to move. [serverNow] is the mover's best guess of
/// the server clock. [result] is set when the move ends the game.
Map<String, dynamic> moveUpdate(
  OnlineGameData g,
  String uci,
  DateTime serverNow, {
  GameResult? result,
  int penaltyMs = 0,
}) {
  final PieceSide side = g.turn;
  final int used = g.lastMoveAt == null
      ? 0
      : math.max(0, serverNow.difference(g.lastMoveAt!).inMilliseconds);
  final int left = math.max(0, g.msOf(side) - used - penaltyMs) + g.incMs;
  final Map<String, dynamic> u = <String, dynamic>{
    'moves': <String>[...g.moves, uci],
    side == PieceSide.white ? 'whiteMs' : 'blackMs': left,
    'lastMoveAt': kServerTime,
    'drawOffer': null,
  };
  if (result != null) {
    u.addAll(
      _finish(
        g,
        winner: result.winner == null ? null : g.uidOf(result.winner!),
        reason: result.reason,
      ),
    );
  }
  return u;
}

Map<String, dynamic> resignUpdate(OnlineGameData g, String uid) =>
    _finish(g, winner: g.opponentOf(uid), reason: GameEndReason.resignation);

Map<String, dynamic> offerDrawUpdate(String uid) => <String, dynamic>{
  'drawOffer': uid,
};

Map<String, dynamic> answerDrawUpdate(OnlineGameData g, bool accept) => accept
    ? _finish(g, winner: null, reason: GameEndReason.agreement)
    : <String, dynamic>{'drawOffer': null};

/// The side to move ran out of time. Before both sides moved, the game
/// is aborted instead, so nobody loses rating for a game that never began.
Map<String, dynamic> timeoutUpdate(OnlineGameData g) {
  if (g.ply < 2) return abortUpdate();
  final PieceSide loser = g.turn;
  final (ChessGame game, _) = g.replay();
  final bool draw = game.position.hasOnlyKing(loser.opposite);
  return _finish(
    g,
    winner: draw ? null : g.uidOf(loser.opposite),
    reason: GameEndReason.timeout,
  );
}

Map<String, dynamic> abortUpdate() => <String, dynamic>{
  'status': OnlineGameStatus.aborted.name,
  'drawOffer': null,
  'finishedAt': kServerTime,
};

Map<String, dynamic> acceptChallengeUpdate() => <String, dynamic>{
  'status': OnlineGameStatus.active.name,
  'lastMoveAt': kServerTime,
};

Map<String, dynamic> declineChallengeUpdate() => <String, dynamic>{
  'status': OnlineGameStatus.declined.name,
  'finishedAt': kServerTime,
};

/// Whether the side to move has run out of time at [serverNow].
bool isFlagged(OnlineGameData g, DateTime serverNow) =>
    g.isActive &&
    g.lastMoveAt != null &&
    g.timeLeft(g.turn, serverNow) == Duration.zero;

/// The changes to the player's own profile once a rated game is over.
Map<String, dynamic>? ratingUpdate(
  OnlineGameData g,
  String uid,
  PlayerProfile current,
) {
  final PieceSide? side = g.sideOf(uid);
  final PlayerOutcome? o = g.outcomeFor(uid);
  if (side == null || o == null || !g.rated || g.ratingDoneFor(side)) {
    return null;
  }
  return <String, dynamic>{
    'rating': current.rating + g.deltasOf(side).forOutcome(o),
    'gamesPlayed': current.gamesPlayed + 1,
    'wins': current.wins + (o == PlayerOutcome.win ? 1 : 0),
    'draws': current.draws + (o == PlayerOutcome.draw ? 1 : 0),
    'losses': current.losses + (o == PlayerOutcome.loss ? 1 : 0),
    'lastRatedGame': g.id,
  };
}

/// Length of a player's friend code.
const int kFriendCodeLength = 6;

/// Friend codes avoid letters that are easy to mix up (0/O, 1/I).
const String _codeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

String newFriendCode([math.Random? random]) {
  final math.Random r = random ?? math.Random.secure();
  return String.fromCharCodes(
    List<int>.generate(
      6,
      (_) => _codeAlphabet.codeUnitAt(r.nextInt(_codeAlphabet.length)),
    ),
  );
}

/// Length of the code a player shares to start a game with a friend.
const int kRoomCodeLength = 4;

/// A short game code, from the same easy-to-read letters as friend codes.
String newRoomCode([math.Random? random]) {
  final math.Random r = random ?? math.Random.secure();
  return String.fromCharCodes(
    List<int>.generate(
      kRoomCodeLength,
      (_) => _codeAlphabet.codeUnitAt(r.nextInt(_codeAlphabet.length)),
    ),
  );
}

/// Upper-cases a typed code and drops anything that can't be in one.
String normalizeRoomCode(String input) =>
    input.toUpperCase().split('').where(_codeAlphabet.contains).join();

String normalizeFriendCode(String input) =>
    input.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
