import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../chess/move_quality.dart';
import '../chess/piece.dart';
import '../state/app_settings.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

export '../chess/piece.dart';

/// Sculpted high-contrast monochrome 3D-shaded chess piece illustration.
/// Used across Splash, Onboarding, Auth, Dashboard, Academy, Puzzles, and Profile.
class SculptedChessPiece extends StatelessWidget {
  const SculptedChessPiece({
    super.key,
    required this.type,
    this.side = PieceSide.black,
    this.size = 120,
    this.withPlinth = false,
    this.withConfetti = false,
    this.rimColor,
  });

  final ChessPieceType type;
  final PieceSide side;
  final double size;
  final bool withPlinth;
  final bool withConfetti;
  final Color? rimColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 1.25,
      child: CustomPaint(
        painter: _SculptedPiecePainter(
          type: type,
          side: side,
          withPlinth: withPlinth,
          withConfetti: withConfetti,
          isDarkSurface: context.palette.isDark,
          rimColor: rimColor,
        ),
      ),
    );
  }
}

class _SculptedPiecePainter extends CustomPainter {
  const _SculptedPiecePainter({
    required this.type,
    required this.side,
    required this.withPlinth,
    required this.withConfetti,
    required this.isDarkSurface,
    this.rimColor,
  });

  final ChessPieceType type;
  final PieceSide side;
  final bool withPlinth;
  final bool withConfetti;
  final bool isDarkSurface;
  final Color? rimColor;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    if (withConfetti) {
      _drawConfetti(canvas, size);
    }

    if (withPlinth) {
      final Paint plinthDark = Paint()..color = const Color(0xFF141414);
      final Paint plinthMid = Paint()..color = const Color(0xFF2B2B2B);
      canvas.drawRect(
        Rect.fromLTWH(w * 0.08, h * 0.72, w * 0.84, h * 0.28),
        plinthDark,
      );
      canvas.drawRect(
        Rect.fromLTWH(w * 0.08, h * 0.72, w * 0.36, h * 0.28),
        plinthMid,
      );
    }

    final Rect pieceBounds = Rect.fromLTWH(
      w * 0.14,
      h * 0.04,
      w * 0.72,
      withPlinth ? h * 0.70 : h * 0.88,
    );

    // Subtle ground contact shadow
    if (!withPlinth) {
      final Paint shadowPaint = Paint()
        ..color = (isDarkSurface ? Colors.white : Colors.black).withValues(
          alpha: 0.14,
        )
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.5, pieceBounds.bottom + 2),
          width: pieceBounds.width * 0.78,
          height: 8,
        ),
        shadowPaint,
      );
    }

    final Path silhouette = _buildSilhouette(type, pieceBounds);

    final List<Color> stops = side == PieceSide.black
        ? <Color>[
            const Color(0xFF040404),
            const Color(0xFF262626),
            const Color(0xFF6B6B6B),
            const Color(0xFF141414),
            const Color(0xFF030303),
          ]
        : <Color>[
            const Color(0xFFD0D0D0),
            const Color(0xFFFFFFFF),
            const Color(0xFFF3F3F3),
            const Color(0xFFC8C8C8),
            const Color(0xFF9A9A9A),
          ];

    final Paint fillPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(pieceBounds.left, pieceBounds.top),
        Offset(pieceBounds.right, pieceBounds.top),
        stops,
        const <double>[0.0, 0.22, 0.38, 0.72, 1.0],
      );

    canvas.drawPath(silhouette, fillPaint);

    // Crisp rim outline for neo-brutalist edge separation
    final Color edgeColor =
        rimColor ??
        (side == PieceSide.black
            ? (isDarkSurface ? Colors.white54 : Colors.black)
            : Colors.black54);
    final Paint strokePaint = Paint()
      ..color = edgeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(silhouette, strokePaint);

    // Specular highlight stripe on the left flank
    canvas.save();
    canvas.clipPath(silhouette);
    final Paint shine = Paint()
      ..color = Colors.white.withValues(
        alpha: side == PieceSide.black ? 0.22 : 0.45,
      )
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
    canvas.drawRect(
      Rect.fromLTWH(
        pieceBounds.left + pieceBounds.width * 0.28,
        pieceBounds.top,
        pieceBounds.width * 0.10,
        pieceBounds.height,
      ),
      shine,
    );
    canvas.restore();
  }

  void _drawConfetti(Canvas canvas, Size size) {
    final math.Random rng = math.Random(42);
    final Paint p = Paint()
      ..color = isDarkSurface ? Colors.white70 : Colors.black87;
    for (int i = 0; i < 16; i++) {
      final double x = rng.nextDouble() * size.width;
      final double y = rng.nextDouble() * size.height * 0.72;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rng.nextDouble() * math.pi);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: 4 + rng.nextDouble() * 4,
          height: 2 + rng.nextDouble() * 3,
        ),
        p,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _SculptedPiecePainter oldDelegate) {
    return oldDelegate.type != type ||
        oldDelegate.side != side ||
        oldDelegate.withPlinth != withPlinth ||
        oldDelegate.withConfetti != withConfetti ||
        oldDelegate.isDarkSurface != isDarkSurface ||
        oldDelegate.rimColor != rimColor;
  }
}

/// Editorial 3D-style architectural hero illustration for the Welcome screen:
/// Black king on tall dark cube pedestal flanked by white pawns on monochrome blocks.
class WelcomeHeroArtwork extends StatelessWidget {
  const WelcomeHeroArtwork({super.key, this.height = 240});

  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return LayoutBuilder(
      builder: (context, constraints) {
        final double h = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : height;
        final double scale = (h / 240.0).clamp(0.6, 1.25);

        return SizedBox(
          height: h,
          width: double.infinity,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Diagonal monochrome split background
              Positioned.fill(
                child: CustomPaint(
                  painter: _DiagonalSplitPainter(
                    darkColor: AppColors.jetBlack,
                    lightColor: p.background,
                  ),
                ),
              ),
              // Left white pawn on grey plinth
              Positioned(
                left: 18,
                bottom: 0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SculptedChessPiece(
                      type: ChessPieceType.pawn,
                      side: PieceSide.white,
                      size: 62 * scale,
                    ),
                    Container(
                      width: 82 * scale,
                      height: 76 * scale,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFE5E5E5), Color(0xFFBDBDBD)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        border: Border.all(color: Colors.black26, width: 1),
                      ),
                    ),
                  ],
                ),
              ),
              // Right white pawn on stepped plinth
              Positioned(
                right: 12,
                bottom: 0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SculptedChessPiece(
                      type: ChessPieceType.pawn,
                      side: PieceSide.white,
                      size: 66 * scale,
                    ),
                    Container(
                      width: 84 * scale,
                      height: 62 * scale,
                      color: const Color(0xFF1A1A1A),
                    ),
                  ],
                ),
              ),
              // Center black king on tall jet-black plinth
              Align(
                alignment: Alignment.bottomCenter,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SculptedChessPiece(
                      type: ChessPieceType.king,
                      side: PieceSide.black,
                      size: 98 * scale,
                      rimColor: Colors.white38,
                    ),
                    Container(
                      width: 112 * scale,
                      height: 92 * scale,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF1F1F1F), Color(0xFF050505)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DiagonalSplitPainter extends CustomPainter {
  const _DiagonalSplitPainter({
    required this.darkColor,
    required this.lightColor,
  });

  final Color darkColor;
  final Color lightColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = lightColor);
    final Path diagonal = Path()
      ..moveTo(size.width * 0.25, size.height)
      ..lineTo(size.width, size.height * 0.14)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(diagonal, Paint()..color = darkColor);
  }

  @override
  bool shouldRepaint(covariant _DiagonalSplitPainter oldDelegate) =>
      oldDelegate.darkColor != darkColor ||
      oldDelegate.lightColor != lightColor;
}

/// Perspective monochrome checkerboard floor (used on Splash, Forgot Password, Continue Match).
class PerspectiveChessboardStrip extends StatelessWidget {
  const PerspectiveChessboardStrip({
    super.key,
    this.height = 110,
    this.fadeTop = true,
  });

  final double height;
  final bool fadeTop;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _PerspectiveBoardPainter(fadeTop: fadeTop)),
    );
  }
}

class _PerspectiveBoardPainter extends CustomPainter {
  const _PerspectiveBoardPainter({required this.fadeTop});
  final bool fadeTop;

  @override
  void paint(Canvas canvas, Size size) {
    const int rows = 5;
    const int cols = 8;
    final double vanishingY = -size.height * 0.55;
    final double cx = size.width / 2;

    for (int r = 0; r < rows; r++) {
      final double t0 = r / rows;
      final double t1 = (r + 1) / rows;
      final double y0 = math.pow(t0, 1.45) * size.height;
      final double y1 = math.pow(t1, 1.45) * size.height;

      final double w0 = size.width * (0.48 + 0.72 * t0);
      final double w1 = size.width * (0.48 + 0.72 * t1);

      for (int c = 0; c < cols; c++) {
        final double c0 = c / cols - 0.5;
        final double c1 = (c + 1) / cols - 0.5;

        final Path tile = Path()
          ..moveTo(cx + c0 * w0, y0)
          ..lineTo(cx + c1 * w0, y0)
          ..lineTo(cx + c1 * w1, y1)
          ..lineTo(cx + c0 * w1, y1)
          ..close();

        final bool isLight = (r + c).isEven;
        final double shade = fadeTop ? (0.25 + 0.75 * t1) : 1.0;
        final Color base = isLight
            ? Color.lerp(const Color(0xFF222222), Colors.white, shade)!
            : const Color(0xFF0A0A0A);

        canvas.drawPath(tile, Paint()..color = base);
      }
    }

    if (fadeTop) {
      final Paint fog = Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, vanishingY * 0 + 0),
          Offset(0, size.height * 0.55),
          <Color>[const Color(0xFF000000), const Color(0x00000000)],
        );
      canvas.drawRect(Offset.zero & size, fog);
    }
  }

  @override
  bool shouldRepaint(covariant _PerspectiveBoardPainter oldDelegate) =>
      oldDelegate.fadeTop != fadeTop;
}

/// Isometric 3D mini chessboard used on the Game Analysis `SUGGESTED MOVE` card.
class IsometricMiniBoard extends StatelessWidget {
  const IsometricMiniBoard({super.key, this.size = 110});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * 1.2,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size * 1.2, size),
            painter: _IsometricGridPainter(),
          ),
          const Positioned(
            top: 8,
            child: SculptedChessPiece(
              type: ChessPieceType.queen,
              side: PieceSide.white,
              size: 48,
            ),
          ),
        ],
      ),
    );
  }
}

class _IsometricGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double cx = size.width * 0.5;
    final double cy = size.height * 0.58;
    const int n = 4;
    final double dx = size.width * 0.10;
    final double dy = size.height * 0.065;

    for (int r = 0; r < n; r++) {
      for (int c = 0; c < n; c++) {
        final double x = cx + (c - r) * dx;
        final double y = cy + (c + r - n) * dy;
        final Path p = Path()
          ..moveTo(x, y - dy)
          ..lineTo(x + dx, y)
          ..lineTo(x, y + dy)
          ..lineTo(x - dx, y)
          ..close();
        final bool light = (r + c).isEven;
        canvas.drawPath(
          p,
          Paint()
            ..color = light ? const Color(0xFFF2F2F2) : const Color(0xFF141414),
        );
        canvas.drawPath(
          p,
          Paint()
            ..color = Colors.black26
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.6,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Interactive Neo-Brutalist 8x8 chessboard used by the live match, puzzles,
/// analysis and lessons. Pieces slide when a move is played, captured pieces
/// fade out, a king in check glows, and pieces can be tapped or dragged.
class ChessBoardWidget extends StatefulWidget {
  const ChessBoardWidget({
    super.key,
    required this.board,
    this.boardTheme = BoardThemeType.classic,
    this.selectedSquare,
    this.legalTargets = const <int>{},
    this.lastMoveFrom,
    this.lastMoveTo,
    this.checkSquare,
    this.hintSquares = const <int>{},
    this.premoveSquares = const <int>{},
    this.premoving = false,
    this.fallenKing,
    this.flipped = false,
    this.showCoordinates = true,
    this.enableDrag = true,
    this.animationDuration = const Duration(milliseconds: 220),
    this.lastMoveQuality,
    this.onSquareTap,
  });

  /// 64-element row-major board (`0 = a8` .. `63 = h1`).
  final List<BoardPiece?> board;
  final BoardThemeType boardTheme;
  final int? selectedSquare;
  final Set<int> legalTargets;
  final int? lastMoveFrom;
  final int? lastMoveTo;

  /// Square of a king in check (drawn in red).
  final int? checkSquare;

  /// Squares to emphasise, e.g. a hint or a suggested move.
  final Set<int> hintSquares;

  /// From and to squares of a move set in advance (drawn in blue).
  final Set<int> premoveSquares;

  /// [legalTargets] are for a move in advance, so they are blue too.
  final bool premoving;

  /// Square of the beaten king, which falls over.
  final int? fallenKing;

  /// Draws the board from black's side (a8 bottom-right).
  final bool flipped;
  final bool showCoordinates;

  /// Lets the player drag a piece; a drop is reported as two taps (the piece's
  /// square, then the target), so callers only need [onSquareTap].
  final bool enableDrag;
  final Duration animationDuration;

  /// Grade of the last move, drawn as an icon on the moved piece.
  final MoveQuality? lastMoveQuality;

  /// Called with the real board square (0 = a8), regardless of [flipped].
  final ValueChanged<int>? onSquareTap;

  @override
  State<ChessBoardWidget> createState() => _ChessBoardWidgetState();
}

class _Slide {
  const _Slide(this.piece, this.from, this.to);
  final BoardPiece piece;
  final int from;
  final int to;
}

class _ChessBoardWidgetState extends State<ChessBoardWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim =
      AnimationController(vsync: this, duration: widget.animationDuration)
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed && mounted) setState(() {});
        });
  List<_Slide> _slides = const <_Slide>[];
  List<(BoardPiece, int)> _fading = const <(BoardPiece, int)>[];

  int? _dragFrom;
  Offset? _dragPos;
  bool _dropped = false;

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ChessBoardWidget old) {
    super.didUpdateWidget(old);
    final bool dropped = _dropped;
    _dropped = false;
    final int? from = widget.lastMoveFrom;
    final int? to = widget.lastMoveTo;
    if (from == null || to == null) return;
    if (from == old.lastMoveFrom &&
        to == old.lastMoveTo &&
        _sameBoard(old.board, widget.board)) {
      return;
    }
    final BoardPiece? moved = _at(widget.board, to);
    final BoardPiece? before = _at(old.board, from);
    // Only a forward move animates: the piece left [from] and now stands on
    // [to]. Undo and new games simply redraw.
    if (moved == null ||
        before == null ||
        before.side != moved.side ||
        _at(widget.board, from) != null) {
      return;
    }
    final List<_Slide> slides = <_Slide>[if (!dropped) _Slide(moved, from, to)];
    final List<(BoardPiece, int)> fading = <(BoardPiece, int)>[];
    final BoardPiece? taken = _at(old.board, to);
    if (taken != null && taken.side != moved.side) fading.add((taken, to));
    // En passant: a pawn moved diagonally onto an empty square.
    if (before.type == ChessPieceType.pawn &&
        taken == null &&
        from % 8 != to % 8) {
      final int victim = (from ~/ 8) * 8 + to % 8;
      final BoardPiece? v = _at(old.board, victim);
      if (v != null) fading.add((v, victim));
    }
    // Castling: the rook slides too.
    if (moved.type == ChessPieceType.king && (to % 8 - from % 8).abs() == 2) {
      final int row = to ~/ 8;
      final bool kingSide = to % 8 > from % 8;
      final int rookFrom = row * 8 + (kingSide ? 7 : 0);
      final int rookTo = row * 8 + (kingSide ? 5 : 3);
      final BoardPiece? rook = _at(widget.board, rookTo);
      if (rook != null) slides.add(_Slide(rook, rookFrom, rookTo));
    }
    if (slides.isEmpty && fading.isEmpty) return;
    _slides = slides;
    _fading = fading;
    _anim.duration = widget.animationDuration;
    _anim.forward(from: 0);
  }

  static BoardPiece? _at(List<BoardPiece?> b, int i) =>
      i >= 0 && i < b.length ? b[i] : null;

  static bool _sameBoard(List<BoardPiece?> a, List<BoardPiece?> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  Offset _origin(int square, double cell) {
    final int cellIndex = widget.flipped ? 63 - square : square;
    return Offset((cellIndex % 8) * cell, (cellIndex ~/ 8) * cell);
  }

  int? _squareAt(Offset local, double size) {
    if (local.dx < 0 || local.dy < 0 || local.dx >= size || local.dy >= size) {
      return null;
    }
    final double cell = size / 8;
    final int cellIndex = (local.dy ~/ cell) * 8 + (local.dx ~/ cell);
    return widget.flipped ? 63 - cellIndex : cellIndex;
  }

  void _tap(int square) => widget.onSquareTap?.call(square);

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        double height = constraints.maxHeight;
        if (!height.isFinite) {
          // In a scrolling page a tablet's width would push the clocks and
          // buttons off screen, so the board also fits the screen's height.
          final double screen = MediaQuery.sizeOf(context).height;
          height = screen > 0 ? screen * 0.66 : width;
        }
        // Rank numbers sit in a strip left of the board and file letters in
        // a strip under it, so they never cover a piece.
        final double gutter = widget.showCoordinates
            ? (math.min(width, height) * 0.04).clamp(14.0, 22.0)
            : 0;
        final double side = math.max(
          0,
          math.min(width - gutter, height - gutter),
        );
        final Widget board = Container(
          key: const ValueKey('board-surface'),
          width: side,
          height: side,
          decoration: BoxDecoration(
            border: Border.all(color: p.strongBorder, width: 1.5),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, inner) => _buildBoard(inner.maxWidth),
          ),
        );
        return Align(
          alignment: Alignment.topCenter,
          heightFactor: 1,
          child: SizedBox(
            width: side + gutter,
            height: side + gutter,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(left: gutter, top: 0, child: board),
                if (widget.showCoordinates)
                  _coordinates(
                    side: side,
                    gutter: gutter,
                    color: p.textSecondary,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Rank numbers left of the board and file letters under it, centred on
  /// their row or column, in the app's own font.
  Widget _coordinates({
    required double side,
    required double gutter,
    required Color color,
  }) {
    // The board's 1.5 border is outside its squares.
    const double border = 1.5;
    final double cell = (side - border * 2) / 8;
    final double font = (gutter * 0.62).clamp(10.0, 14.0);
    const List<String> files = ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h'];
    final TextStyle style = AppTypography.body(
      size: font,
      weight: 700,
      color: color,
    ).copyWith(height: 1);

    Widget label(String text) => Center(
      child: Text(text, textScaler: TextScaler.noScaling, style: style),
    );

    return Positioned.fill(
      child: IgnorePointer(
        key: const ValueKey('board-ranks'),
        child: Stack(
          children: [
            for (int row = 0; row < 8; row++)
              Positioned(
                left: 0,
                width: gutter,
                top: border + row * cell,
                height: cell,
                child: label('${widget.flipped ? row + 1 : 8 - row}'),
              ),
            for (int col = 0; col < 8; col++)
              Positioned(
                left: gutter + border + col * cell,
                width: cell,
                top: side,
                height: gutter,
                child: label(files[widget.flipped ? 7 - col : col]),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBoard(double size) {
    final double cell = size / 8;
    final bool interactive = widget.onSquareTap != null;
    final Color targetColor = widget.premoving
        ? AppColors.royalBlue
        : AppColors.emerald;
    final Set<int> hidden = <int>{
      if (_anim.isAnimating) ..._slides.map((s) => s.to),
      if (_dragFrom != null && _dragPos != null) _dragFrom!,
    };

    final List<Widget> layers = <Widget>[
      RepaintBoundary(
        child: CustomPaint(
          size: Size.square(size),
          painter: _BoardSurfacePainter(theme: widget.boardTheme),
        ),
      ),
      RepaintBoundary(
        child: CustomPaint(
          size: Size.square(size),
          painter: _BoardMarksPainter(
            flipped: widget.flipped,
            selected: widget.selectedSquare,
            lastFrom: widget.lastMoveFrom,
            lastTo: widget.lastMoveTo,
            hints: widget.hintSquares,
            premove: widget.premoveSquares,
          ),
        ),
      ),
      if (widget.checkSquare != null)
        Positioned.fromRect(
          rect: _origin(widget.checkSquare!, cell) & Size.square(cell),
          child: IgnorePointer(
            child: TweenAnimationBuilder<double>(
              key: ValueKey<int>(widget.checkSquare!),
              tween: Tween<double>(begin: 0, end: 1),
              duration: const Duration(milliseconds: 420),
              curve: Curves.easeOutBack,
              builder: (context, t, _) => DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFE53935).withValues(alpha: 0.95),
                      const Color(0xFFE53935).withValues(alpha: 0.55 * t),
                      const Color(0x00E53935),
                    ],
                    stops: [0, 0.55 * t.clamp(0.2, 1.0), 1],
                  ),
                ),
              ),
            ),
          ),
        ),
      for (int sq = 0; sq < 64; sq++)
        if (_at(widget.board, sq) != null && !hidden.contains(sq))
          Positioned.fromRect(
            key: ValueKey<String>('piece-$sq'),
            rect: _origin(sq, cell) & Size.square(cell),
            child: AnimatedScale(
              scale: widget.selectedSquare == sq ? 1.1 : 1,
              duration: const Duration(milliseconds: 140),
              curve: Curves.easeOut,
              child: sq == widget.fallenKing
                  ? _FallingKing(piece: widget.board[sq]!)
                  : sq == widget.checkSquare
                  ? _ShakingKing(piece: widget.board[sq]!)
                  : _PieceView(piece: widget.board[sq]!),
            ),
          ),
      for (final int sq in widget.legalTargets)
        Positioned.fromRect(
          key: ValueKey<String>('target-$sq-${widget.selectedSquare}'),
          rect: _origin(sq, cell) & Size.square(cell),
          child: IgnorePointer(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOutBack,
              builder: (context, t, child) =>
                  Transform.scale(scale: t, child: child),
              child: Center(
                child: _at(widget.board, sq) == null
                    ? Container(
                        width: cell * 0.28,
                        height: cell * 0.28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: targetColor.withValues(alpha: 0.75),
                        ),
                      )
                    : Container(
                        width: cell * 0.9,
                        height: cell * 0.9,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: targetColor, width: 2.5),
                        ),
                      ),
              ),
            ),
          ),
        ),
      if (_anim.isAnimating)
        AnimatedBuilder(
          animation: _anim,
          builder: (context, _) {
            final double t = Curves.easeOutCubic.transform(_anim.value);
            return Stack(
              children: [
                for (final (BoardPiece piece, int sq) in _fading)
                  Positioned.fromRect(
                    rect: _origin(sq, cell) & Size.square(cell),
                    child: Opacity(
                      opacity: (1 - t).clamp(0.0, 1.0),
                      child: Transform.scale(
                        scale: 1 - 0.35 * t,
                        child: _PieceView(piece: piece),
                      ),
                    ),
                  ),
                for (final _Slide s in _slides)
                  Positioned.fromRect(
                    rect:
                        Offset.lerp(
                          _origin(s.from, cell),
                          _origin(s.to, cell),
                          t,
                        )! &
                        Size.square(cell),
                    child: _PieceView(piece: s.piece),
                  ),
              ],
            );
          },
        ),
      // Above the pieces, so a piece on an edge square can't hide them.
      if (widget.lastMoveQuality != null &&
          widget.lastMoveTo != null &&
          !_anim.isAnimating)
        Positioned(
          key: ValueKey<String>(
            'move-quality-${widget.lastMoveTo}-${widget.lastMoveQuality!.name}',
          ),
          left: _origin(widget.lastMoveTo!, cell).dx + cell * 0.58,
          top: _origin(widget.lastMoveTo!, cell).dy + cell * 0.02,
          child: IgnorePointer(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutBack,
              builder: (context, t, child) =>
                  Transform.scale(scale: t, child: child),
              child: MoveQualityIcon(
                quality: widget.lastMoveQuality!,
                size: cell * 0.4,
              ),
            ),
          ),
        ),
      if (_dragFrom != null &&
          _dragPos != null &&
          _at(widget.board, _dragFrom!) != null)
        Positioned.fromRect(
          rect: Rect.fromCenter(
            center: _dragPos!,
            width: cell * 1.3,
            height: cell * 1.3,
          ),
          child: IgnorePointer(
            child: _PieceView(piece: widget.board[_dragFrom!]!),
          ),
        ),
    ];

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: interactive
          ? (d) {
              final int? sq = _squareAt(d.localPosition, size);
              if (sq != null) _tap(sq);
            }
          : null,
      onPanStart: interactive && widget.enableDrag
          ? (d) {
              final int? sq = _squareAt(d.localPosition, size);
              if (sq == null || _at(widget.board, sq) == null) return;
              if (widget.selectedSquare != sq) _tap(sq);
              setState(() {
                _dragFrom = sq;
                _dragPos = d.localPosition;
              });
            }
          : null,
      onPanUpdate: interactive && widget.enableDrag
          ? (d) {
              if (_dragFrom == null) return;
              setState(() => _dragPos = d.localPosition);
            }
          : null,
      onPanEnd: interactive && widget.enableDrag
          ? (d) {
              final int? from = _dragFrom;
              final Offset? pos = _dragPos;
              setState(() {
                _dragFrom = null;
                _dragPos = null;
              });
              if (from == null || pos == null) return;
              final int? to = _squareAt(pos, size);
              if (to == null || to == from) return;
              // The parent selects on drag start; only drop onto a square it
              // offered, so a drag never acts on an unselected piece.
              if (widget.selectedSquare != from) return;
              // A move in advance isn't played yet, so it still slides later.
              _dropped = !widget.premoving && widget.legalTargets.contains(to);
              _tap(to);
            }
          : null,
      onPanCancel: () => setState(() {
        _dragFrom = null;
        _dragPos = null;
      }),
      child: SizedBox.square(
        dimension: size,
        child: Stack(clipBehavior: Clip.none, children: layers),
      ),
    );
  }
}

/// A king in check trembles for a moment.
class _ShakingKing extends StatelessWidget {
  const _ShakingKing({required this.piece});
  final BoardPiece piece;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween<double>(begin: 0, end: 1),
    duration: const Duration(milliseconds: 560),
    builder: (context, t, child) => Transform.rotate(
      angle: math.sin(t * math.pi * 7) * 0.16 * (1 - t),
      alignment: Alignment.bottomCenter,
      child: child,
    ),
    child: _PieceView(piece: piece),
  );
}

/// The beaten king wobbles, then falls on its side and bounces.
class _FallingKing extends StatelessWidget {
  const _FallingKing({required this.piece});
  final BoardPiece piece;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween<double>(begin: 0, end: 1),
    duration: const Duration(milliseconds: 1000),
    builder: (context, t, child) {
      const double start = 0.32;
      final double fall = t <= start
          ? 0
          : Curves.bounceOut.transform((t - start) / (1 - start));
      final double wobble = t <= start
          ? math.sin(t / start * math.pi * 3) * 0.12
          : 0;
      return LayoutBuilder(
        builder: (context, box) => Transform.translate(
          offset: Offset(0, box.maxHeight * 0.16 * fall),
          child: Transform.rotate(
            angle: wobble + fall * math.pi * 0.47,
            child: child,
          ),
        ),
      );
    },
    child: _PieceView(piece: piece),
  );
}

/// A single board piece at any size, e.g. in the list of captured pieces.
class ChessPieceIcon extends StatelessWidget {
  const ChessPieceIcon({
    super.key,
    required this.piece,
    this.size = 24,
    this.pieceSet,
  });

  final BoardPiece piece;
  final double size;

  /// The set to draw with; null follows the settings.
  final PieceSetType? pieceSet;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: _PieceView(piece: piece, pieceSet: pieceSet, scale: 1),
  );
}

class _PieceView extends StatelessWidget {
  const _PieceView({required this.piece, this.pieceSet, this.scale});
  final BoardPiece piece;
  final PieceSetType? pieceSet;

  /// Size of the piece within its square; null follows the settings.
  final double? scale;

  @override
  Widget build(BuildContext context) {
    final AppSettingsController? settings = AppSettingsScope.maybeOf(context);
    final String? folder = (pieceSet ?? settings?.pieceSet)?.folder;
    final double size = scale ?? settings?.pieceScale ?? 1;
    final Widget art = folder == null
        ? CustomPaint(
            size: Size.infinite,
            painter: _Board2DPiecePainter(type: piece.type, side: piece.side),
          )
        : SizedBox.expand(
            child: Image.asset(
              pieceAsset(folder, piece.type, piece.side),
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
              gaplessPlayback: true,
            ),
          );
    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.all(0.5),
        child: size == 1
            ? art
            : Transform.scale(
                key: const ValueKey('piece-scaled'),
                scale: size,
                child: art,
              ),
      ),
    );
  }
}

/// The picture of a piece in a piece set folder, e.g. assets/pieces/fantasy/wN.png.
String pieceAsset(String folder, ChessPieceType type, PieceSide side) {
  final String letter = switch (type) {
    ChessPieceType.king => 'K',
    ChessPieceType.queen => 'Q',
    ChessPieceType.rook => 'R',
    ChessPieceType.bishop => 'B',
    ChessPieceType.knight => 'N',
    ChessPieceType.pawn => 'P',
  };
  return 'assets/pieces/$folder/${side == PieceSide.white ? 'w' : 'b'}$letter.png';
}

/// Static wooden or polished surface of the board. It never changes during a
/// game, so it sits in its own layer and is painted once.
class _BoardSurfacePainter extends CustomPainter {
  _BoardSurfacePainter({required this.theme});

  final BoardThemeType theme;

  @override
  void paint(Canvas canvas, Size size) {
    final double cell = size.width / 8;
    final (Color light, Color dark) = theme.colors;
    final Paint paint = Paint();
    final bool wood =
        theme == BoardThemeType.wood || theme == BoardThemeType.walnut;
    for (int i = 0; i < 64; i++) {
      final int row = i ~/ 8;
      final int col = i % 8;
      final bool isLight = (row + col).isEven;
      final Rect r = Rect.fromLTWH(
        col * cell,
        row * cell,
        cell + 0.5,
        cell + 0.5,
      );
      final Color base = isLight ? light : dark;
      // Each square catches the light a little differently, like real inlay.
      paint.shader = ui.Gradient.linear(
        r.topLeft,
        r.bottomRight,
        <Color>[
          Color.lerp(base, Colors.white, isLight ? 0.10 : 0.07)!,
          base,
          Color.lerp(base, Colors.black, isLight ? 0.06 : 0.10)!,
        ],
        const <double>[0, 0.55, 1],
      );
      canvas.drawRect(r, paint);
      if (wood) _grain(canvas, r, isLight, i);
    }
    paint.shader = null;

    // Soft vignette and a sheen so the board reads as a lit physical object.
    final Rect all = Offset.zero & size;
    canvas.drawRect(
      all,
      Paint()
        ..shader = ui.Gradient.radial(
          all.center,
          size.width * 0.75,
          <Color>[const Color(0x00000000), const Color(0x26000000)],
          const <double>[0.55, 1],
        ),
    );
    canvas.drawRect(
      all,
      Paint()
        ..shader = ui.Gradient.linear(all.topLeft, all.center, <Color>[
          const Color(0x1AFFFFFF),
          const Color(0x00FFFFFF),
        ]),
    );
  }

  void _grain(Canvas canvas, Rect r, bool light, int seed) {
    final math.Random rng = math.Random(seed * 7919 + 13);
    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    // Light squares run their grain across, dark ones down, as in a real board.
    final bool across = light;
    final int count = 7 + rng.nextInt(4);
    canvas.save();
    canvas.clipRect(r);
    for (int k = 0; k < count; k++) {
      final double offset = rng.nextDouble();
      final double wave = (rng.nextDouble() - 0.5) * r.shortestSide * 0.12;
      final double alpha = 0.05 + rng.nextDouble() * 0.09;
      line
        ..strokeWidth = 0.6 + rng.nextDouble() * 1.1
        ..color = (light ? const Color(0xFF8B5A2B) : const Color(0xFF4A2A12))
            .withValues(alpha: alpha);
      final Path p = Path();
      if (across) {
        final double y = r.top + offset * r.height;
        p.moveTo(r.left - 2, y);
        p.cubicTo(
          r.left + r.width * 0.33,
          y + wave,
          r.left + r.width * 0.66,
          y - wave,
          r.right + 2,
          y + wave * 0.5,
        );
      } else {
        final double x = r.left + offset * r.width;
        p.moveTo(x, r.top - 2);
        p.cubicTo(
          x + wave,
          r.top + r.height * 0.33,
          x - wave,
          r.top + r.height * 0.66,
          x + wave * 0.5,
          r.bottom + 2,
        );
      }
      canvas.drawPath(p, line);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BoardSurfacePainter old) => old.theme != theme;
}

/// Move, selection and hint marks drawn over the board surface.
class _BoardMarksPainter extends CustomPainter {
  _BoardMarksPainter({
    required this.flipped,
    required this.selected,
    required this.lastFrom,
    required this.lastTo,
    required this.hints,
    required this.premove,
  });

  final bool flipped;
  final int? selected;
  final int? lastFrom;
  final int? lastTo;
  final Set<int> hints;
  final Set<int> premove;

  @override
  void paint(Canvas canvas, Size size) {
    final double cell = size.width / 8;
    final Paint paint = Paint();
    void mark(int sq, Color color) {
      final int cellIndex = flipped ? 63 - sq : sq;
      paint.color = color;
      canvas.drawRect(
        Rect.fromLTWH(
          (cellIndex % 8) * cell,
          (cellIndex ~/ 8) * cell,
          cell + 0.5,
          cell + 0.5,
        ),
        paint,
      );
    }

    if (lastFrom != null) mark(lastFrom!, const Color(0x55E8C547));
    if (lastTo != null) mark(lastTo!, const Color(0x70E8C547));
    for (final int sq in hints) {
      mark(sq, AppColors.emerald.withValues(alpha: 0.45));
    }
    for (final int sq in premove) {
      mark(sq, AppColors.royalBlue.withValues(alpha: 0.55));
    }
    if (selected != null) mark(selected!, const Color(0x6622C55E));
  }

  @override
  bool shouldRepaint(covariant _BoardMarksPainter old) =>
      old.flipped != flipped ||
      old.selected != selected ||
      old.lastFrom != lastFrom ||
      old.lastTo != lastTo ||
      !setEquals(old.hints, hints) ||
      !setEquals(old.premove, premove);
}

/// Compact 8x8 thumbnail chessboard used on Dashboard, Academy, Puzzles, and Settings.
class MiniChessBoard extends StatelessWidget {
  const MiniChessBoard({
    super.key,
    this.size = 76,
    this.boardTheme = BoardThemeType.classic,
    this.showPieces = true,
    this.board,
  });

  final double size;
  final BoardThemeType boardTheme;
  final bool showPieces;

  /// Pieces to draw (a8 first); the starting position when null.
  final List<BoardPiece?>? board;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final String? folder = AppSettingsScope.maybeOf(context)?.pieceSet.folder;
    final PieceSetImages? images = folder == null || !showPieces
        ? null
        : PieceSetImages.of(folder);
    Widget paint() => CustomPaint(
      painter: _MiniBoardPainter(
        theme: boardTheme,
        showPieces: showPieces,
        board: board,
        images: images,
        imagesReady: images?.ready ?? false,
      ),
    );
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        border: Border.all(color: p.strongBorder, width: 1),
      ),
      child: RepaintBoundary(
        child: images == null || images.ready
            ? paint()
            : ListenableBuilder(listenable: images, builder: (_, _) => paint()),
      ),
    );
  }
}

/// The twelve pictures of a piece set, decoded once and shared, so a painter
/// such as the mini board can draw them without a widget for each piece.
class PieceSetImages extends ChangeNotifier {
  PieceSetImages._(this.folder) {
    _load();
  }

  static final Map<String, PieceSetImages> _sets = <String, PieceSetImages>{};

  /// The shared pictures of the set in assets/pieces/[folder]; loading
  /// starts on the first call.
  static PieceSetImages of(String folder) =>
      _sets.putIfAbsent(folder, () => PieceSetImages._(folder));

  /// Forgets every loaded set, so tests can load one again.
  @visibleForTesting
  static void clearCache() => _sets.clear();

  final String folder;
  final Map<String, ui.Image> _images = <String, ui.Image>{};

  bool get ready => _images.length == 12;

  ui.Image? image(ChessPieceType type, PieceSide side) =>
      _images[pieceAsset(folder, type, side)];

  Future<void> _load() async {
    try {
      for (final ChessPieceType type in ChessPieceType.values) {
        for (final PieceSide side in PieceSide.values) {
          final String path = pieceAsset(folder, type, side);
          final ByteData data = await rootBundle.load(path);
          final ui.Codec codec = await ui.instantiateImageCodec(
            data.buffer.asUint8List(),
            targetWidth: 128,
          );
          _images[path] = (await codec.getNextFrame()).image;
        }
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Piece pictures for $folder unavailable: $e');
    }
  }
}

class _MiniBoardPainter extends CustomPainter {
  _MiniBoardPainter({
    required this.theme,
    required this.showPieces,
    this.board,
    this.images,
    this.imagesReady = false,
  });

  final BoardThemeType theme;
  final bool showPieces;
  final List<BoardPiece?>? board;

  /// The chosen set's pictures; null draws the classic pieces in code.
  final PieceSetImages? images;
  final bool imagesReady;

  static final List<BoardPiece?> _start = defaultStartingBoard();

  @override
  void paint(Canvas canvas, Size size) {
    final double cell = size.width / 8;
    final (Color light, Color dark) = theme.colors;
    final Paint paint = Paint();
    for (int i = 0; i < 64; i++) {
      final int r = i ~/ 8;
      final int c = i % 8;
      paint.color = (r + c).isEven ? light : dark;
      final Rect sq = Rect.fromLTWH(c * cell, r * cell, cell + 0.4, cell + 0.4);
      canvas.drawRect(sq, paint);
      final BoardPiece? piece = showPieces ? (board ?? _start)[i] : null;
      if (piece != null && images != null) {
        // Until the pictures are decoded the square stays empty, rather
        // than flashing the other set.
        final ui.Image? img = images!.image(piece.type, piece.side);
        if (img != null) {
          canvas.drawImageRect(
            img,
            Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
            Rect.fromLTWH(c * cell, r * cell, cell, cell),
            Paint()..filterQuality = FilterQuality.medium,
          );
        }
      } else if (piece != null) {
        canvas.save();
        canvas.translate(sq.left, sq.top);
        ChessPieceArt.paint(
          canvas,
          Size.square(cell),
          piece.type,
          piece.side,
          shadow: false,
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MiniBoardPainter old) =>
      old.theme != theme ||
      old.showPieces != showPieces ||
      old.images != images ||
      old.imagesReady != imagesReady ||
      !identical(old.board, board);
}

/// Shaded Staunton piece for 8x8 chessboards.
class _Board2DPiecePainter extends CustomPainter {
  const _Board2DPiecePainter({required this.type, required this.side});
  final ChessPieceType type;
  final PieceSide side;

  /// The artwork leaves a margin inside its 100 x 100 box. On the board the
  /// pieces are drawn a little larger, so they fill more of each square.
  static const double boardScale = 1.12;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height * 0.52);
    canvas.scale(boardScale);
    canvas.translate(-size.width / 2, -size.height * 0.52);
    ChessPieceArt.paint(canvas, size, type, side);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _Board2DPiecePainter oldDelegate) =>
      oldDelegate.type != type || oldDelegate.side != side;
}

/// Realistic, lit Staunton pieces drawn from vector paths.
///
/// Each piece is recorded once into a [ui.Picture] in a 100 x 100 space and
/// replayed at any size, so drawing a full board costs 32 picture draws.
class ChessPieceArt {
  ChessPieceArt._();

  static final Map<int, ui.Picture> _cache = <int, ui.Picture>{};

  static void paint(
    Canvas canvas,
    Size size,
    ChessPieceType type,
    PieceSide side, {
    bool shadow = true,
  }) {
    final double s = math.min(size.width, size.height) / 100;
    if (s <= 0) return;
    final int key = (type.index * 2 + side.index) * 2 + (shadow ? 1 : 0);
    final ui.Picture picture = _cache.putIfAbsent(
      key,
      () => _record(type, side, shadow),
    );
    canvas.save();
    canvas.translate((size.width - 100 * s) / 2, (size.height - 100 * s) / 2);
    canvas.scale(s);
    canvas.drawPicture(picture);
    canvas.restore();
  }

  static ui.Picture _record(ChessPieceType type, PieceSide side, bool shadow) {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    _draw(canvas, type, side, shadow);
    return recorder.endRecording();
  }

  static void _draw(
    Canvas canvas,
    ChessPieceType type,
    PieceSide side,
    bool shadow,
  ) {
    final bool white = side == PieceSide.white;
    final Path body = _stauntonPath(type);

    if (shadow) {
      canvas.drawOval(
        const Rect.fromLTWH(14, 86, 72, 11),
        Paint()
          ..color = const Color(0x55000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
    }

    // Body: warm ivory or ebony, lit from the upper left.
    canvas.drawPath(
      body,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(22, 8),
          const Offset(78, 96),
          white
              ? const <Color>[
                  Color(0xFFFFFEFA),
                  Color(0xFFF2E8D6),
                  Color(0xFFD2C1A2),
                ]
              : const <Color>[
                  Color(0xFF5E5852),
                  Color(0xFF2B2724),
                  Color(0xFF0C0B0A),
                ],
          const <double>[0, 0.5, 1],
        ),
    );

    // Turned-wood roundness: bright rim on the left, shade on the right.
    canvas.save();
    canvas.clipPath(body);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 100, 100),
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(15, 0),
          const Offset(85, 0),
          <Color>[
            Colors.white.withValues(alpha: white ? 0.0 : 0.0),
            Colors.white.withValues(alpha: white ? 0.55 : 0.30),
            Colors.white.withValues(alpha: 0.0),
            Colors.black.withValues(alpha: 0.0),
            Colors.black.withValues(alpha: white ? 0.22 : 0.35),
          ],
          const <double>[0, 0.24, 0.48, 0.66, 1],
        ),
    );
    // Gloss highlight near the top of the piece.
    canvas.drawOval(
      const Rect.fromLTWH(30, 8, 18, 40),
      Paint()
        ..color = Colors.white.withValues(alpha: white ? 0.35 : 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.restore();

    // Carved details: bands, collars, eyes.
    final Paint detail = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..color = white
          ? const Color(0xFF3A2C1E).withValues(alpha: 0.55)
          : Colors.white.withValues(alpha: 0.30);
    _details(canvas, type, detail, white);

    // Outline. Dark pieces get a faint light halo so they stay readable on
    // dark squares.
    if (!white) {
      canvas.drawPath(
        body,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.2
          ..strokeJoin = StrokeJoin.round
          ..color = const Color(0x99C9C2B8),
      );
    }
    canvas.drawPath(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round
        ..color = white ? const Color(0xFF2A1F15) : const Color(0xFF000000),
    );
  }

  static void _details(Canvas c, ChessPieceType type, Paint d, bool white) {
    // Base bands shared by every piece.
    c.drawLine(const Offset(26, 75), const Offset(74, 75), d);
    c.drawLine(const Offset(19, 82), const Offset(81, 82), d);
    switch (type) {
      case ChessPieceType.pawn:
        c.drawLine(const Offset(36, 44), const Offset(64, 44), d);
      case ChessPieceType.rook:
        c.drawLine(const Offset(29, 30), const Offset(71, 30), d);
        c.drawLine(const Offset(34, 36), const Offset(66, 36), d);
      case ChessPieceType.bishop:
        c.drawLine(const Offset(37, 51), const Offset(63, 51), d);
        // The mitre's slit.
        c.drawLine(
          const Offset(57, 25),
          const Offset(49, 37),
          Paint()
            ..strokeWidth = 2.6
            ..strokeCap = StrokeCap.round
            ..color = white ? const Color(0xFF2A1F15) : const Color(0xFFBDB6AC),
        );
      case ChessPieceType.queen:
        c.drawLine(const Offset(31, 57), const Offset(69, 57), d);
      case ChessPieceType.king:
        c.drawLine(const Offset(33, 52), const Offset(67, 52), d);
      case ChessPieceType.knight:
        // Mane and eye.
        final Path mane = Path()
          ..moveTo(56, 18)
          ..cubicTo(66, 26, 70, 44, 67, 70);
        c.drawPath(mane, d);
        c.drawOval(
          const Rect.fromLTWH(36, 26, 6, 4.5),
          Paint()
            ..color = white ? const Color(0xFF2A1F15) : const Color(0xFFD8D1C6),
        );
        c.drawCircle(
          const Offset(21, 48),
          1.6,
          Paint()
            ..color = white ? const Color(0xFF2A1F15) : const Color(0xFFD8D1C6),
        );
    }
  }
}

final Map<ChessPieceType, Path> _stauntonCache = <ChessPieceType, Path>{};

/// Outline of a Staunton piece in a 100 x 100 box (pieces stand on y = 93).
Path _stauntonPath(ChessPieceType type) =>
    _stauntonCache.putIfAbsent(type, () => _buildStaunton(type));

Path _buildStaunton(ChessPieceType type) {
  // Each part is its own path and they are merged with a union, so the
  // winding direction of overlapping parts can never punch holes.
  Path oval(Rect r) => Path()..addOval(r);
  Path circle(Offset c, double radius) =>
      oval(Rect.fromCircle(center: c, radius: radius));
  Path rrect(double l, double t, double r, double b, double radius) =>
      Path()..addRRect(RRect.fromLTRBR(l, t, r, b, Radius.circular(radius)));
  Path poly(void Function(Path) draw) {
    final Path p = Path();
    draw(p);
    return p..close();
  }

  // A flared stem from a collar down to the base band.
  Path stem(double top, double topHalf) => poly(
    (p) => p
      ..moveTo(50 - topHalf, top)
      ..cubicTo(50 - topHalf - 1, top + 10, 36, 69, 28, 75)
      ..lineTo(72, 75)
      ..cubicTo(64, 69, 50 + topHalf + 1, top + 10, 50 + topHalf, top),
  );

  final List<Path> parts = <Path>[
    rrect(25, 73, 75, 82, 3),
    rrect(17, 80, 83, 93, 4),
  ];
  switch (type) {
    case ChessPieceType.pawn:
      parts.addAll(<Path>[
        circle(const Offset(50, 27), 13),
        oval(const Rect.fromLTWH(34, 39, 32, 8)),
        stem(45, 9),
      ]);
    case ChessPieceType.rook:
      parts.add(
        poly(
          (p) => p
            ..moveTo(27, 13)
            ..lineTo(37, 13)
            ..lineTo(37, 20)
            ..lineTo(45, 20)
            ..lineTo(45, 13)
            ..lineTo(55, 13)
            ..lineTo(55, 20)
            ..lineTo(63, 20)
            ..lineTo(63, 13)
            ..lineTo(73, 13)
            ..lineTo(73, 30)
            ..lineTo(66, 36)
            ..cubicTo(65, 52, 66, 64, 71, 75)
            ..lineTo(29, 75)
            ..cubicTo(34, 64, 35, 52, 34, 36)
            ..lineTo(27, 30),
        ),
      );
    case ChessPieceType.knight:
      parts.add(
        poly(
          (p) => p
            ..moveTo(29, 75)
            ..cubicTo(29, 66, 35, 59, 42, 53)
            ..lineTo(35, 55)
            ..cubicTo(29, 58, 22, 59, 18, 56)
            ..cubicTo(13, 53, 13, 46, 17, 42)
            ..cubicTo(24, 32, 34, 22, 45, 16)
            ..lineTo(49, 5)
            ..lineTo(56, 15)
            ..cubicTo(73, 22, 81, 44, 74, 75),
        ),
      );
    case ChessPieceType.bishop:
      parts.addAll(<Path>[
        circle(const Offset(50, 11), 5.5),
        poly(
          (p) => p
            ..moveTo(50, 16)
            ..cubicTo(65, 25, 69, 38, 61, 49)
            ..lineTo(39, 49)
            ..cubicTo(31, 38, 35, 25, 50, 16),
        ),
        oval(const Rect.fromLTWH(35, 46, 30, 8)),
        stem(52, 8),
      ]);
    case ChessPieceType.queen:
      for (final Offset ball in const <Offset>[
        Offset(19, 26),
        Offset(33.5, 17),
        Offset(50, 12),
        Offset(66.5, 17),
        Offset(81, 26),
      ]) {
        parts.add(circle(ball, 4.6));
      }
      parts.addAll(<Path>[
        poly(
          (p) => p
            ..moveTo(20, 29)
            ..lineTo(33, 47)
            ..lineTo(34.5, 20)
            ..lineTo(44, 44)
            ..lineTo(50, 15)
            ..lineTo(56, 44)
            ..lineTo(65.5, 20)
            ..lineTo(67, 47)
            ..lineTo(80, 29)
            ..lineTo(70, 58)
            ..lineTo(30, 58),
        ),
        oval(const Rect.fromLTWH(29, 54, 42, 8)),
        stem(60, 12),
      ]);
    case ChessPieceType.king:
      parts.addAll(<Path>[
        rrect(46.5, 3, 53.5, 24, 1),
        rrect(40, 8, 60, 14.5, 1),
        poly(
          (p) => p
            ..moveTo(29, 36)
            ..cubicTo(22, 25, 38, 19, 50, 27)
            ..cubicTo(62, 19, 78, 25, 71, 36)
            ..lineTo(65, 51)
            ..lineTo(35, 51),
        ),
        oval(const Rect.fromLTWH(31, 48, 38, 8)),
        stem(55, 12),
      ]);
  }
  return parts.reduce((a, b) => Path.combine(PathOperation.union, a, b));
}

/// Staunton silhouette scaled into [r] (used by the larger hero artwork).
Path _buildSilhouette(ChessPieceType type, Rect r) {
  final Float64List m = Float64List(16)
    ..[0] = r.width / 100
    ..[5] = r.height / 100
    ..[10] = 1
    ..[12] = r.left
    ..[13] = r.top
    ..[15] = 1;
  return _stauntonPath(type).transform(m);
}

/// Returns a standard initial or midgame 64-square board layout.
List<BoardPiece?> defaultStartingBoard() {
  final List<BoardPiece?> b = List<BoardPiece?>.filled(64, null);
  const List<ChessPieceType> backRank = [
    ChessPieceType.rook,
    ChessPieceType.knight,
    ChessPieceType.bishop,
    ChessPieceType.queen,
    ChessPieceType.king,
    ChessPieceType.bishop,
    ChessPieceType.knight,
    ChessPieceType.rook,
  ];
  for (int i = 0; i < 8; i++) {
    b[i] = BoardPiece(backRank[i], PieceSide.black);
    b[8 + i] = const BoardPiece(ChessPieceType.pawn, PieceSide.black);
    b[48 + i] = const BoardPiece(ChessPieceType.pawn, PieceSide.white);
    b[56 + i] = BoardPiece(backRank[i], PieceSide.white);
  }
  return b;
}

/// Italian Game sample position shown on Dribbble Slide 5 (`Live Match`).
List<BoardPiece?> italianMidgameBoard() {
  final List<BoardPiece?> b = List<BoardPiece?>.filled(64, null);
  // Black back rank (row 0)
  b[0] = const BoardPiece(ChessPieceType.rook, PieceSide.black);
  b[2] = const BoardPiece(ChessPieceType.bishop, PieceSide.black);
  b[3] = const BoardPiece(ChessPieceType.queen, PieceSide.black);
  b[4] = const BoardPiece(ChessPieceType.king, PieceSide.black);
  b[5] = const BoardPiece(ChessPieceType.bishop, PieceSide.black);
  b[7] = const BoardPiece(ChessPieceType.rook, PieceSide.black);
  // Black pawns & developed knight
  for (int c in [0, 1, 2, 5, 6, 7]) {
    b[8 + c] = const BoardPiece(ChessPieceType.pawn, PieceSide.black);
  }
  b[18] = const BoardPiece(ChessPieceType.knight, PieceSide.black); // c6
  b[19] = const BoardPiece(ChessPieceType.pawn, PieceSide.black); // d6
  b[21] = const BoardPiece(ChessPieceType.knight, PieceSide.black); // f6
  b[28] = const BoardPiece(ChessPieceType.pawn, PieceSide.black); // e5
  // White active pieces
  b[34] = const BoardPiece(ChessPieceType.bishop, PieceSide.white); // c4
  b[36] = const BoardPiece(ChessPieceType.pawn, PieceSide.white); // e4
  b[42] = const BoardPiece(ChessPieceType.knight, PieceSide.white); // c3
  b[45] = const BoardPiece(ChessPieceType.knight, PieceSide.white); // f3
  for (int c in [0, 1, 2, 3, 5, 6, 7]) {
    b[48 + c] = const BoardPiece(ChessPieceType.pawn, PieceSide.white);
  }
  b[56] = const BoardPiece(ChessPieceType.rook, PieceSide.white);
  b[58] = const BoardPiece(ChessPieceType.bishop, PieceSide.white);
  b[59] = const BoardPiece(ChessPieceType.queen, PieceSide.white);
  b[60] = const BoardPiece(ChessPieceType.king, PieceSide.white);
  b[63] = const BoardPiece(ChessPieceType.rook, PieceSide.white);
  return b;
}

/// Round icon for a [MoveQuality], as on a move's piece.
class MoveQualityIcon extends StatelessWidget {
  const MoveQualityIcon({super.key, required this.quality, this.size = 18});

  final MoveQuality quality;
  final double size;

  static Color colorOf(MoveQuality q) => switch (q) {
    MoveQuality.brilliant => const Color(0xFF1BACA6),
    MoveQuality.best => const Color(0xFF5FA83A),
    MoveQuality.good => const Color(0xFF8BB26B),
    MoveQuality.book => const Color(0xFFA88865),
    MoveQuality.inaccuracy => const Color(0xFFE8B82A),
    MoveQuality.mistake => const Color(0xFFE5862A),
    MoveQuality.blunder => const Color(0xFFD23B33),
  };

  @override
  Widget build(BuildContext context) {
    final double inner = size * 0.62;
    final Widget mark = switch (quality) {
      MoveQuality.best => Icon(
        Icons.star_rounded,
        size: inner,
        color: Colors.white,
      ),
      MoveQuality.good => Icon(
        Icons.check_rounded,
        size: inner,
        color: Colors.white,
      ),
      MoveQuality.book => Icon(
        Icons.menu_book_rounded,
        size: inner * 0.9,
        color: Colors.white,
      ),
      _ => Text(
        switch (quality) {
          MoveQuality.brilliant => '!!',
          MoveQuality.inaccuracy => '?!',
          MoveQuality.mistake => '?',
          _ => '??',
        },
        style: TextStyle(
          fontSize: size * 0.46,
          height: 1,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          letterSpacing: -0.5,
        ),
      ),
    };
    return Container(
      key: ValueKey<String>('move-quality-icon-${quality.name}'),
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colorOf(quality),
        border: Border.all(color: Colors.white, width: size * 0.07),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x55000000),
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: mark,
    );
  }
}
