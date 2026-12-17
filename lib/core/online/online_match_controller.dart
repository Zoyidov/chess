import 'dart:async';

import 'package:flutter/foundation.dart';

import '../chess/chess_game.dart';
import '../chess/premove.dart';
import 'online_game_logic.dart';
import 'online_models.dart';
import 'online_service.dart';

/// Board state for one online game. Moves the player makes show at once
/// and are sent to the server; the opponent's moves arrive from it.
class OnlineMatchController extends ChangeNotifier {
  OnlineMatchController({
    required this.service,
    required this.gameId,
    required this.myUid,
    this.tickInterval = const Duration(milliseconds: 200),
  }) {
    _sub = service
        .watchGame(gameId)
        .listen(
          _onGame,
          onError: (Object e) {
            _error = e is OnlineException ? e.code : 'network';
            notifyListeners();
          },
        );
  }

  final OnlineService service;
  final String gameId;
  final String myUid;
  final Duration tickInterval;

  late final StreamSubscription<OnlineGameData?> _sub;
  OnlineGameData? _data;
  ChessGame _game = ChessGame();
  bool _loaded = false;
  bool _missing = false;
  bool _corrupt = false;
  String? _error;

  /// A move sent to the server that it has not confirmed yet.
  String? _pendingUci;
  Duration? _frozenLeft;
  int? _selected;
  Set<int> _targets = <int>{};
  ({int from, int to})? _pendingPromotion;
  bool _flipOverride = false;
  bool _timeoutClaimed = false;
  bool _ratingRequested = false;
  bool _disposed = false;
  Timer? _ticker;

  Premove? _premove;
  Timer? _premoveTimer;

  /// The move that will be played as soon as it is this player's turn.
  Premove? get premove => _premove;

  /// Ticks while the clock runs, so only the clocks redraw.
  final ValueNotifier<int> clockTick = ValueNotifier<int>(0);

  OnlineGameData? get data => _data;
  bool get loaded => _loaded;

  /// The game no longer exists on the server.
  bool get missing => _missing;

  /// The server sent a move that is not legal here.
  bool get corrupt => _corrupt;

  /// Code of the last failed action (see [OnlineException.code]).
  String? get error => _error;
  ChessGame get game => _game;
  ChessPosition get position => _game.position;
  List<BoardPiece?> get board => position.board;
  int? get selected => _selected;
  Set<int> get legalTargets => _targets;
  ({int from, int to})? get pendingPromotion => _pendingPromotion;
  bool get sending => _pendingUci != null;

  PieceSide get mySide => _data?.sideOf(myUid) ?? PieceSide.white;
  PieceSide get opponentSide => mySide.opposite;
  bool get flipped => (mySide == PieceSide.black) != _flipOverride;
  PieceSide get bottomSide => flipped ? PieceSide.black : PieceSide.white;
  PieceSide get turn => _game.turn;

  bool get isActive => _data?.isActive ?? false;
  bool get isPending => _data?.status == OnlineGameStatus.pending;
  bool get isOver => (_data?.isOver ?? false) || _missing;
  bool get isMyTurn =>
      isActive && !_corrupt && _pendingUci == null && turn == mySide;

  /// The opponent is thinking, so a move can be set in advance.
  bool get canPremove => isActive && !_corrupt && turn == opponentSide;

  /// The opponent offered a draw and waits for an answer.
  bool get drawOffered =>
      isActive && _data?.drawOffer != null && _data!.drawOffer != myUid;

  /// This player's draw offer is waiting.
  bool get myDrawOfferPending => isActive && _data?.drawOffer == myUid;

  /// Before both players moved, leaving cancels the game without rating.
  bool get canAbort => isActive && (_data?.ply ?? 0) < 2;

  GameResult? get result => _data?.gameResult;
  int? get myRatingChange => _data?.ratingChangeFor(myUid);

  int? get lastFrom => _game.lastMove?.move.from;
  int? get lastTo => _game.lastMove?.move.to;
  int? get checkSquare =>
      position.isInCheck() ? position.kingSquare(position.sideToMove) : null;

  Duration timeLeft(PieceSide side) {
    final OnlineGameData? d = _data;
    if (d == null) return Duration.zero;
    if (_pendingUci != null && side == mySide) {
      // Our clock stopped when we moved; the server has not seen it yet.
      return _frozenLeft ?? Duration(milliseconds: d.msOf(side));
    }
    if (_pendingUci != null && side == opponentSide) {
      return Duration(milliseconds: d.msOf(side));
    }
    return d.timeLeft(side, service.serverNow());
  }

  String nameOf(PieceSide side) => _data?.nameOf(side) ?? '';
  int ratingOf(PieceSide side) => _data?.ratingOf(side) ?? 0;

  // ------------------------------------------------------------- server

  void _onGame(OnlineGameData? g) {
    if (_disposed) return;
    _loaded = true;
    if (g == null) {
      _missing = true;
      _stopTicker();
      notifyListeners();
      return;
    }
    _data = g;
    if (_pendingUci != null && g.ply > 0 && g.moves.last == _pendingUci) {
      _pendingUci = null;
    } else if (_pendingUci != null && g.ply >= _game.moves.length) {
      // Server moved on without our move (e.g. we flagged): follow it.
      _pendingUci = null;
    }
    if (_pendingUci == null) _syncBoard(g);
    if (isMyTurn) {
      // Squares picked while the opponent was thinking become real moves.
      if (_selected != null && position[_selected!]?.side == mySide) {
        _targets = _legalTargets(_selected!);
      } else {
        _clearSelection();
      }
      _schedulePremove();
    }
    if (g.isActive) {
      _ticker ??= Timer.periodic(tickInterval, (_) => _tick());
    } else {
      _stopTicker();
      _clearSelection();
      _dropPremove();
      _pendingPromotion = null;
    }
    _maybeApplyRating(g);
    notifyListeners();
  }

  void _syncBoard(OnlineGameData g) {
    final List<String> have = [for (final m in _game.moves) m.move.uci];
    final bool extends_ =
        have.length <= g.moves.length &&
        listEquals(have, g.moves.sublist(0, have.length));
    if (extends_) {
      for (final String uci in g.moves.skip(have.length)) {
        if (_game.playText(uci) == null) {
          _corrupt = true;
          break;
        }
      }
    } else {
      final (ChessGame rebuilt, int ok) = g.replay();
      _game = rebuilt;
      _corrupt = ok != g.moves.length && !rebuilt.isOver;
      _clearSelection();
    }
    if (_selected != null && position[_selected!]?.side != mySide) {
      _clearSelection();
    }
  }

  void _maybeApplyRating(OnlineGameData g) {
    if (_ratingRequested || g.status != OnlineGameStatus.finished) return;
    final PieceSide? side = g.sideOf(myUid);
    if (!g.rated || side == null || g.ratingDoneFor(side)) return;
    _ratingRequested = true;
    service.applyRating(g).catchError((Object e) {
      debugPrint('Rating update failed: $e');
      _ratingRequested = false;
    });
  }

  void _tick() {
    if (_disposed) return;
    final OnlineGameData? g = _data;
    if (g == null || !g.isActive) {
      _stopTicker();
      return;
    }
    if (_pendingUci == null &&
        !_timeoutClaimed &&
        isFlagged(g, service.serverNow())) {
      _timeoutClaimed = true;
      service.claimTimeout(g).catchError((Object e) {
        // The server clock may be a moment behind: try again shortly.
        Future<void>.delayed(const Duration(seconds: 2), () {
          _timeoutClaimed = false;
        });
      });
    }
    clockTick.value++;
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  // -------------------------------------------------------------- input

  Set<int> _legalTargets(int from) =>
      position.legalMovesFrom(from).map((m) => m.to).toSet();

  void _dropPremove() {
    _premove = null;
    _premoveTimer?.cancel();
    _premoveTimer = null;
  }

  /// Plays the premove a moment after the opponent's move, so that move is
  /// seen first.
  void _schedulePremove() {
    if (_premove == null || _premoveTimer != null) return;
    _premoveTimer = Timer(const Duration(milliseconds: 180), () {
      final ChessMove? m = _premove?.resolve(position);
      _dropPremove();
      if (_disposed) return;
      if (m != null && isMyTurn) {
        _send(m);
      } else {
        notifyListeners();
      }
    });
  }

  void _tapPremove(int sq) {
    final int? from = _selected;
    if (_premove != null) {
      _dropPremove();
    } else if (from != null && _targets.contains(sq)) {
      _premove = Premove(from, sq);
      _clearSelection();
      notifyListeners();
      return;
    }
    if (position[sq]?.side == mySide && from != sq) {
      _selected = sq;
      _targets = premoveTargets(position, sq);
    } else {
      _clearSelection();
    }
    notifyListeners();
  }

  void tapSquare(int sq) {
    if (canPremove) {
      _tapPremove(sq);
      return;
    }
    if (!isMyTurn || _pendingPromotion != null) return;
    // Touching the board before the premove goes out takes it back.
    _dropPremove();
    final BoardPiece? piece = position[sq];
    if (_selected != null && _targets.contains(sq)) {
      _tryMove(_selected!, sq);
      return;
    }
    if (piece != null && piece.side == mySide) {
      if (_selected == sq) {
        _clearSelection();
      } else {
        _selected = sq;
        _targets = _legalTargets(sq);
      }
    } else {
      _clearSelection();
    }
    notifyListeners();
  }

  void _tryMove(int from, int to) {
    final List<ChessMove> c = position
        .legalMovesFrom(from)
        .where((m) => m.to == to)
        .toList();
    if (c.isEmpty) return;
    if (c.first.promotion != null) {
      _pendingPromotion = (from: from, to: to);
      notifyListeners();
      return;
    }
    _send(c.first);
  }

  void choosePromotion(ChessPieceType type) {
    final ({int from, int to})? p = _pendingPromotion;
    if (p == null) return;
    _pendingPromotion = null;
    final ChessMove? m = position
        .legalMovesFrom(p.from)
        .where((m) => m.to == p.to && m.promotion == type)
        .firstOrNull;
    if (m != null) {
      _send(m);
    } else {
      notifyListeners();
    }
  }

  void cancelPromotion() {
    _pendingPromotion = null;
    _clearSelection();
    notifyListeners();
  }

  /// Plays [move] for this player (also used by tests).
  bool playMove(ChessMove move) {
    if (!isMyTurn || !position.isLegal(move)) return false;
    _send(move);
    return true;
  }

  void _send(ChessMove move) {
    final OnlineGameData? g = _data;
    if (g == null) return;
    final PlayedMove? played = _game.play(move);
    if (played == null) return;
    _pendingUci = played.move.uci;
    _frozenLeft =
        g.timeLeft(mySide, service.serverNow()) +
        Duration(milliseconds: g.incMs);
    _clearSelection();
    _error = null;
    notifyListeners();
    final GameResult? r = _game.result;
    service.sendMove(g, played.move.uci, result: r).catchError((Object e) {
      if (_disposed) return;
      _error = e is OnlineException ? e.code : 'network';
      _pendingUci = null;
      _dropPremove();
      _clearSelection();
      // Go back to what the server has.
      final OnlineGameData? now = _data;
      if (now != null) {
        _game = now.replay().$1;
      }
      notifyListeners();
    });
  }

  void _clearSelection() {
    _selected = null;
    _targets = <int>{};
  }

  void flipBoard() {
    _flipOverride = !_flipOverride;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> _run(Future<void> Function(OnlineGameData g) action) async {
    final OnlineGameData? g = _data;
    if (g == null) return;
    try {
      await action(g);
    } catch (e) {
      _error = e is OnlineException ? e.code : 'network';
      notifyListeners();
    }
  }

  Future<void> resign() =>
      _run((g) => canAbort ? service.abort(g) : service.resign(g));
  Future<void> offerDraw() => _run(service.offerDraw);
  Future<void> answerDraw(bool accept) =>
      _run((g) => service.answerDraw(g, accept));

  @override
  void dispose() {
    _disposed = true;
    _sub.cancel();
    _premoveTimer?.cancel();
    _stopTicker();
    clockTick.dispose();
    super.dispose();
  }
}
