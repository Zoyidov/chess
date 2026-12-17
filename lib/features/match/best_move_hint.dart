import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import '../../core/chess/chess_ai.dart';
import '../../core/chess/chess_engine.dart';

/// The engine's best move for one position, shown on the board for a few
/// seconds. Only the account the server marks for it can ask (see
/// `OnlineService.canSeeBestMove`); the screens decide when it is allowed.
class BestMoveHint extends ChangeNotifier {
  BestMoveHint({this.showFor = const Duration(seconds: 5)});

  /// How long the squares stay lit.
  final Duration showFor;

  String? _fen;
  Set<int> _squares = const <int>{};
  Timer? _timer;
  int _ask = 0;
  bool _disposed = false;

  /// From and to squares of the best move, while the board still shows the
  /// position it was found for.
  Set<int> squaresFor(String fen) => fen == _fen ? _squares : const <int>{};

  /// Finds the best move for [fen] and lights it up.
  Future<void> show(String fen) async {
    final int ask = ++_ask;
    final (String?, int) found = kIsWeb
        ? await ChessAi.analyseAsync(fen)
        : await compute(ChessAi.analyse, fen);
    final String? uci = found.$1;
    if (_disposed || ask != _ask || uci == null || uci.length < 4) return;
    _fen = fen;
    _squares = <int>{
      squareFromName(uci.substring(0, 2)),
      squareFromName(uci.substring(2, 4)),
    };
    notifyListeners();
    _timer?.cancel();
    _timer = Timer(showFor, clear);
  }

  void clear() {
    _timer?.cancel();
    _ask++;
    if (_squares.isEmpty) return;
    _squares = const <int>{};
    _fen = null;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}

/// Wraps the line under the board. Holding it for [holdFor] asks for the
/// best move when [enabled]; otherwise it is the plain line, with nothing
/// that looks like a button.
class SecretBestMoveArea extends StatefulWidget {
  const SecretBestMoveArea({
    super.key,
    required this.enabled,
    required this.onAsk,
    required this.child,
    this.holdFor = kLongPressTimeout,
  });

  final bool enabled;
  final VoidCallback onAsk;
  final Widget child;

  /// How long the line has to be held.
  final Duration holdFor;

  @override
  State<SecretBestMoveArea> createState() => _SecretBestMoveAreaState();
}

class _SecretBestMoveAreaState extends State<SecretBestMoveArea> {
  /// How far the finger may drift. An ordinary long press gives up after
  /// 18 pixels, which a finger easily drifts in a hold of several seconds.
  double get _drift => widget.holdFor > kLongPressTimeout ? 60 : kTouchSlop;

  Timer? _hold;
  int? _pointer;
  Offset _start = Offset.zero;

  void _down(PointerDownEvent e) {
    if (_pointer != null) return;
    _pointer = e.pointer;
    _start = e.position;
    _hold = Timer(widget.holdFor, () {
      _hold = null;
      widget.onAsk();
    });
  }

  void _move(PointerMoveEvent e) {
    if (e.pointer == _pointer && (e.position - _start).distance > _drift) {
      _cancel();
    }
  }

  void _up(PointerEvent e) {
    if (e.pointer != _pointer) return;
    _cancel();
    _pointer = null;
  }

  void _cancel() {
    _hold?.cancel();
    _hold = null;
  }

  @override
  void didUpdateWidget(covariant SecretBestMoveArea old) {
    super.didUpdateWidget(old);
    if (!widget.enabled) {
      _cancel();
      _pointer = null;
    }
  }

  @override
  void dispose() {
    _cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    return Listener(
      key: const ValueKey('secret-best-move'),
      behavior: HitTestBehavior.opaque,
      onPointerDown: _down,
      onPointerMove: _move,
      onPointerUp: _up,
      onPointerCancel: _up,
      child: widget.child,
    );
  }
}
