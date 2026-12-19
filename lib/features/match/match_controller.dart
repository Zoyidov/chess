import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/chess/chess_ai.dart';
import '../../core/chess/chess_game.dart';
import '../../core/chess/openings.dart';
import '../../core/chess/premove.dart';
import '../../core/state/app_settings.dart';

/// A move waiting for the player to pick the promotion piece.
class PendingPromotion {
  const PendingPromotion(this.from, this.to, this.side);

  final int from;
  final int to;
  final PieceSide side;
}

/// Runs one live game: rules, clocks, the AI opponent and the board's
/// selection state. The UI listens and calls the actions.
class MatchController extends ChangeNotifier {
  MatchController({
    required this.mode,
    this.aiLevel = AiDifficultyLevel.medium,
    this.humanSide = PieceSide.white,
    this.timeControl = const Duration(minutes: 10),
    this.increment = Duration.zero,
    String fen = kStartFen,
    this.aiMoveFinder,
    this.aiMoveDelay = const Duration(milliseconds: 350),
    this.aiMoveTimeout = const Duration(seconds: 8),
    this.opening,
  }) : _game = ChessGame(fen: fen) {
    _flipped = vsAi && humanSide == PieceSide.black;
    _remaining = _freshClocks();
    _scheduleAi();
  }

  final GameModeType mode;
  final AiDifficultyLevel aiLevel;

  /// The side the human plays against the AI (ignored in local games).
  final PieceSide humanSide;

  /// Starting time per side; null plays the game with no clock, so
  /// nobody can lose on time.
  final Duration? timeControl;
  final Duration increment;

  /// The game has no clock.
  bool get untimed => timeControl == null;

  Map<PieceSide, Duration> _freshClocks() => <PieceSide, Duration>{
    PieceSide.white: timeControl ?? Duration.zero,
    PieceSide.black: timeControl ?? Duration.zero,
  };

  /// Delay before the AI starts thinking, so its move doesn't land
  /// in the same frame as the player's.
  final Duration aiMoveDelay;

  /// Longest wait for the AI; after it the first legal move is played.
  final Duration aiMoveTimeout;

  /// Opening the AI plays while the game follows it; null lets it search.
  final ChessOpening? opening;

  /// Override for tests; defaults to a background-isolate search.
  final Future<String?> Function(String fen, int level)? aiMoveFinder;

  ChessGame _game;
  int? _selected;
  Set<int> _targets = <int>{};
  PendingPromotion? _pendingPromotion;
  bool _flipped = false;
  bool _aiThinking = false;
  int _generation = 0;
  late Map<PieceSide, Duration> _remaining;
  final Stopwatch _turnWatch = Stopwatch();

  /// Ticks while a clock runs, so the UI can redraw only the clocks.
  final ValueNotifier<int> clockTick = ValueNotifier<int>(0);
  Timer? _ticker;
  Timer? _aiTimer;

  Premove? _premove;
  Timer? _premoveTimer;

  /// The move that will be played as soon as it is this player's turn.
  Premove? get premove => _premove;
  bool _disposed = false;

  /// Online and friend games have no server yet, so they are played
  /// against the AI (online) or on one device (friend).
  bool get vsAi => mode == GameModeType.ai || mode == GameModeType.online;

  ChessGame get game => _game;
  ChessPosition get position => _game.position;
  List<BoardPiece?> get board => _game.position.board;
  int? get selected => _selected;
  Set<int> get legalTargets => _targets;
  PendingPromotion? get pendingPromotion => _pendingPromotion;
  bool get flipped => _flipped;
  bool get aiThinking => _aiThinking;
  GameResult? get result => _game.result;
  bool get isOver => _game.isOver;
  PieceSide get turn => _game.turn;
  PieceSide get aiSide => humanSide.opposite;

  bool get isHumanTurn => !vsAi || turn == humanSide;

  /// Side shown at the bottom of the board.
  PieceSide get bottomSide => _flipped ? PieceSide.black : PieceSide.white;

  int? get lastFrom => _game.lastMove?.move.from;
  int? get lastTo => _game.lastMove?.move.to;

  /// King square of the side to move when it is in check.
  int? get checkSquare =>
      position.isInCheck() ? position.kingSquare(position.sideToMove) : null;

  bool get clockRunning => _ticker != null;

  /// Remaining time for [side], including the running turn. Untimed games
  /// have no clock; check [untimed] before showing this.
  Duration timeLeft(PieceSide side) {
    final Duration base = _remaining[side]!;
    if (side == turn && _turnWatch.isRunning) {
      final Duration left = base - _turnWatch.elapsed;
      return left.isNegative ? Duration.zero : left;
    }
    return base;
  }

  // ---------------------------------------------------------------- input

  /// Handles a tap on board square [sq]. Selecting, re-selecting and moving
  /// are all done here; promotions wait for [choosePromotion].
  void tapSquare(int sq) {
    if (canPremove) {
      _tapPremove(sq);
      return;
    }
    // Touching the board before the premove goes out takes it back.
    _dropPremove();
    if (isOver || !isHumanTurn || _pendingPromotion != null || _aiThinking) {
      return;
    }
    final BoardPiece? piece = position[sq];
    if (_selected != null && _targets.contains(sq)) {
      _tryMove(_selected!, sq);
      return;
    }
    if (piece != null && piece.side == turn) {
      if (_selected == sq) {
        _clearSelection();
      } else {
        _selected = sq;
        _targets = position.legalMovesFrom(sq).map((m) => m.to).toSet();
      }
    } else {
      _clearSelection();
    }
    notifyListeners();
  }

  /// The AI is thinking, so a move can be set in advance.
  bool get canPremove => vsAi && !isOver && turn == aiSide;

  void _dropPremove() {
    _premove = null;
    _premoveTimer?.cancel();
    _premoveTimer = null;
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
    if (position[sq]?.side == humanSide && from != sq) {
      _selected = sq;
      _targets = premoveTargets(position, sq);
    } else {
      _clearSelection();
    }
    notifyListeners();
  }

  /// Plays the premove a moment after the AI's move, so that move is seen
  /// first.
  void _schedulePremove() {
    if (_premove == null) return;
    _premoveTimer?.cancel();
    _premoveTimer = Timer(const Duration(milliseconds: 180), () {
      final ChessMove? m = _premove?.resolve(position);
      _dropPremove();
      if (_disposed) return;
      if (m != null && !isOver && isHumanTurn) {
        _apply(m);
      } else {
        notifyListeners();
      }
    });
  }

  void _tryMove(int from, int to) {
    final List<ChessMove> candidates = position
        .legalMovesFrom(from)
        .where((m) => m.to == to)
        .toList();
    if (candidates.isEmpty) return;
    if (candidates.first.promotion != null) {
      _pendingPromotion = PendingPromotion(from, to, turn);
      notifyListeners();
      return;
    }
    _apply(candidates.first);
  }

  void choosePromotion(ChessPieceType type) {
    final PendingPromotion? p = _pendingPromotion;
    if (p == null) return;
    _pendingPromotion = null;
    final ChessMove? move = position
        .legalMovesFrom(p.from)
        .where((m) => m.to == p.to && m.promotion == type)
        .firstOrNull;
    if (move != null) {
      _apply(move);
    } else {
      notifyListeners();
    }
  }

  void cancelPromotion() {
    if (_pendingPromotion == null) return;
    _pendingPromotion = null;
    _clearSelection();
    notifyListeners();
  }

  /// Plays a move directly (used by the AI and tests).
  bool playMove(ChessMove move) {
    if (isOver || !position.isLegal(move)) return false;
    _apply(move);
    return true;
  }

  void _apply(ChessMove move) {
    final PieceSide mover = turn;
    _stopTurnClock(mover, addIncrement: true);
    _game.play(move);
    final int? picked = _selected;
    _clearSelection();
    if (vsAi && mover == aiSide && !_game.isOver) {
      // A piece picked while the AI was thinking stays picked.
      if (picked != null && position[picked]?.side == humanSide) {
        _selected = picked;
        _targets = position.legalMovesFrom(picked).map((m) => m.to).toSet();
      }
      _schedulePremove();
    } else {
      _dropPremove();
    }
    if (_game.isOver) {
      _stopTicker();
    } else {
      _startTurnClock();
    }
    notifyListeners();
    _scheduleAi();
  }

  void _clearSelection() {
    _selected = null;
    _targets = <int>{};
  }

  // ------------------------------------------------------------- commands

  /// Takes back the last move; against the AI also the AI's reply, so it
  /// is the player's turn again.
  void undo() {
    if (_game.moves.isEmpty) return;
    _generation++; // drop any AI search in flight
    _aiThinking = false;
    _pendingPromotion = null;
    _dropPremove();
    final bool wasOver = _game.isOver;
    _stopTurnClock(turn, addIncrement: false);
    _game.undo();
    if (vsAi && turn != humanSide && _game.moves.isNotEmpty) {
      _game.undo();
    }
    _clearSelection();
    if (_game.moves.isNotEmpty && (!_game.isOver)) {
      _startTurnClock();
    } else if (wasOver) {
      _stopTicker();
    }
    notifyListeners();
    _scheduleAi();
  }

  void newGame() {
    _generation++;
    _aiThinking = false;
    _pendingPromotion = null;
    _dropPremove();
    _stopTicker();
    _turnWatch
      ..stop()
      ..reset();
    _game = ChessGame(fen: _game.startFen);
    _remaining = _freshClocks();
    _clearSelection();
    notifyListeners();
    _scheduleAi();
  }

  void flipBoard() {
    _flipped = !_flipped;
    notifyListeners();
  }

  /// The side whose player is acting on this device right now.
  PieceSide get actingSide => vsAi ? humanSide : turn;

  void resign([PieceSide? side]) {
    if (isOver) return;
    _game.resign(side ?? actingSide);
    _endGame();
  }

  void agreeDraw() {
    if (isOver) return;
    _game.agreeDraw();
    _endGame();
  }

  /// The AI accepts a draw offer only when it stands clearly worse.
  bool aiAcceptsDraw() {
    final int score = ChessAi.evaluate(position);
    final int forAi = position.sideToMove == aiSide ? score : -score;
    return forAi < -150;
  }

  void _endGame() {
    _generation++;
    _aiThinking = false;
    _stopTurnClock(turn, addIncrement: false);
    _stopTicker();
    _clearSelection();
    _dropPremove();
    _pendingPromotion = null;
    notifyListeners();
  }

  // ---------------------------------------------------------------- clocks

  void _startTurnClock() {
    if (untimed) return;
    _turnWatch
      ..reset()
      ..start();
    _ticker ??= Timer.periodic(
      const Duration(milliseconds: 200),
      (_) => _tick(),
    );
  }

  void _stopTurnClock(PieceSide side, {required bool addIncrement}) {
    if (_turnWatch.isRunning) {
      Duration left = _remaining[side]! - _turnWatch.elapsed;
      if (left.isNegative) left = Duration.zero;
      if (addIncrement) left += increment;
      _remaining[side] = left;
    }
    _turnWatch
      ..stop()
      ..reset();
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  void _tick() {
    if (_disposed || isOver || untimed) {
      _stopTicker();
      return;
    }
    if (timeLeft(turn) == Duration.zero) {
      final PieceSide flagged = turn;
      _stopTurnClock(flagged, addIncrement: false);
      _remaining[flagged] = Duration.zero;
      _game.flagFall(flagged);
      _endGame();
      return;
    }
    // Only the clocks change: listeners of [clockTick] redraw them without
    // rebuilding the board.
    clockTick.value++;
  }

  /// Test hook: advances the side to move's clock as if [d] had passed.
  @visibleForTesting
  void debugSpendTime(Duration d) {
    if (untimed) return;
    _remaining[turn] = _remaining[turn]! - d;
    _tick();
  }

  // -------------------------------------------------------------------- AI

  void _scheduleAi() {
    if (!vsAi || isOver || turn != aiSide || _aiThinking) return;
    _aiThinking = true;
    final int gen = ++_generation;
    final String fen = position.fen;
    notifyListeners();
    _aiTimer?.cancel();
    _aiTimer = Timer(aiMoveDelay, () async {
      if (_disposed || gen != _generation) return;
      String? uci = _game.startFen == kStartFen
          ? openingBookMove(opening, <String>[
              for (final PlayedMove m in _game.moves) m.move.uci,
            ])
          : null;
      if (uci == null) {
        try {
          // A search that never answers must not leave the board locked.
          uci = await (aiMoveFinder ?? _defaultFinder)(
            fen,
            aiLevel.index,
          ).timeout(aiMoveTimeout);
        } catch (_) {
          uci = null;
        }
      }
      if (_disposed || gen != _generation) return;
      _aiThinking = false;
      ChessMove? move = uci == null ? null : position.parseMove(uci);
      move ??= position.legalMoves.firstOrNull;
      if (move == null) {
        notifyListeners();
        return;
      }
      _apply(move);
    });
  }

  static Future<String?> _defaultFinder(String fen, int level) =>
      // `compute` would run on the UI thread on the web, so use the search
      // that yields to the event loop there.
      kIsWeb
      ? ChessAi.bestMoveUciAsync(fen, level)
      : compute(ChessAi.bestMoveUci, (fen, level));

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    _stopTicker();
    _aiTimer?.cancel();
    _premoveTimer?.cancel();
    clockTick.dispose();
    super.dispose();
  }
}
