import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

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
        ..color = (isDarkSurface ? Colors.white : Colors.black).withValues(alpha: 0.14)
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
    final Color edgeColor = rimColor ??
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
      ..color = Colors.white.withValues(alpha: side == PieceSide.black ? 0.22 : 0.45)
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
      oldDelegate.darkColor != darkColor || oldDelegate.lightColor != lightColor;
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
      child: CustomPaint(
        painter: _PerspectiveBoardPainter(fadeTop: fadeTop),
      ),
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
          Paint()..color = light ? const Color(0xFFF2F2F2) : const Color(0xFF141414),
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

/// Interactive Neo-Brutalist 8x8 Chessboard matching the Dribbble Live Match & Puzzle screens.
class ChessBoardWidget extends StatelessWidget {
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
    this.flipped = false,
    this.showCoordinates = true,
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

  /// Draws the board from black's side (a8 bottom-right).
  final bool flipped;
  final bool showCoordinates;

  /// Called with the real board square (0 = a8), regardless of [flipped].
  final ValueChanged<int>? onSquareTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (Color lightSq, Color darkSq) = boardTheme.colors;
    final List<String> files = flipped
        ? const ['H', 'G', 'F', 'E', 'D', 'C', 'B', 'A']
        : const ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H'];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showCoordinates)
          Padding(
            padding: const EdgeInsets.only(left: 16, bottom: 4),
            child: Row(
              children: files
                  .map(
                    (f) => Expanded(
                      child: Center(
                        child: Text(
                          f,
                          style: AppTypography.body(
                            size: 9,
                            weight: 600,
                            color: p.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (showCoordinates)
              SizedBox(
                width: 16,
                child: AspectRatio(
                  aspectRatio: 1 / 8,
                  child: Column(
                    children: List.generate(8, (row) {
                      return Expanded(
                        child: Center(
                          child: Text(
                            '${flipped ? row + 1 : 8 - row}',
                            style: AppTypography.body(
                              size: 9,
                              weight: 600,
                              color: p.textSecondary,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            Expanded(
              child: AspectRatio(
                aspectRatio: 1,
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: p.strongBorder, width: 1.5),
                  ),
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 8,
                    ),
                    itemCount: 64,
                    itemBuilder: (context, cell) {
                      final int index = flipped ? 63 - cell : cell;
                      final int row = index ~/ 8;
                      final int col = index % 8;
                      final bool isLight = (row + col).isEven;
                      final bool isSelected = selectedSquare == index;
                      final bool isTarget = legalTargets.contains(index);
                      final bool isLastMove =
                          lastMoveFrom == index || lastMoveTo == index;

                      Color squareColor = isLight ? lightSq : darkSq;
                      if (isLastMove) {
                        squareColor = Color.alphaBlend(
                          AppColors.boardLastMove,
                          squareColor,
                        );
                      }
                      if (hintSquares.contains(index)) {
                        squareColor = Color.alphaBlend(
                          AppColors.emerald.withValues(alpha: 0.45),
                          squareColor,
                        );
                      }
                      if (isSelected) {
                        squareColor = Color.alphaBlend(
                          AppColors.boardHighlight,
                          squareColor,
                        );
                      }
                      if (checkSquare == index) {
                        squareColor = Color.alphaBlend(
                          const Color(0xB3E53935),
                          squareColor,
                        );
                      }

                      final BoardPiece? piece =
                          index < board.length ? board[index] : null;

                      return GestureDetector(
                        onTap: onSquareTap == null ? null : () => onSquareTap!(index),
                        child: Container(
                          color: squareColor,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              if (piece != null)
                                Padding(
                                  padding: const EdgeInsets.all(4.5),
                                  child: CustomPaint(
                                    size: const Size.square(double.infinity),
                                    painter: _Board2DPiecePainter(
                                      type: piece.type,
                                      side: piece.side,
                                    ),
                                  ),
                                ),
                              if (isTarget)
                                Container(
                                  width: piece == null ? 10 : 30,
                                  height: piece == null ? 10 : 30,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: piece == null
                                        ? AppColors.emerald.withValues(alpha: 0.75)
                                        : Colors.transparent,
                                    border: piece != null
                                        ? Border.all(
                                            color: AppColors.emerald,
                                            width: 2.5,
                                          )
                                        : null,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
        if (showCoordinates)
          Padding(
            padding: const EdgeInsets.only(left: 16, top: 4),
            child: Row(
              children: files
                  .map(
                    (f) => Expanded(
                      child: Center(
                        child: Text(
                          f,
                          style: AppTypography.body(
                            size: 9,
                            weight: 600,
                            color: p.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
      ],
    );
  }
}

/// Compact 8x8 thumbnail chessboard used on Dashboard, Academy, Puzzles, and Settings.
class MiniChessBoard extends StatelessWidget {
  const MiniChessBoard({
    super.key,
    this.size = 76,
    this.boardTheme = BoardThemeType.classic,
    this.showPieces = true,
  });

  final double size;
  final BoardThemeType boardTheme;
  final bool showPieces;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (Color lightSq, Color darkSq) = boardTheme.colors;
    final List<BoardPiece?> preview = showPieces
        ? defaultStartingBoard()
        : List<BoardPiece?>.filled(64, null);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        border: Border.all(color: p.strongBorder, width: 1),
      ),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 8,
        ),
        itemCount: 64,
        itemBuilder: (context, index) {
          final int r = index ~/ 8;
          final int c = index % 8;
          final bool isLight = (r + c).isEven;
          final BoardPiece? piece = preview[index];
          return Container(
            color: isLight ? lightSq : darkSq,
            child: piece == null
                ? null
                : Padding(
                    padding: const EdgeInsets.all(1),
                    child: CustomPaint(
                      painter: _Board2DPiecePainter(
                        type: piece.type,
                        side: piece.side,
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }
}

/// Crisp vector Staunton 2D piece painter for 8x8 chessboards.
class _Board2DPiecePainter extends CustomPainter {
  const _Board2DPiecePainter({required this.type, required this.side});
  final ChessPieceType type;
  final PieceSide side;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect bounds = Offset.zero & size;
    final Path path = _buildSilhouette(type, bounds);

    final bool isWhite = side == PieceSide.white;
    final Paint fill = Paint()
      ..color = isWhite ? Colors.white : const Color(0xFF151515)
      ..style = PaintingStyle.fill;
    final Paint stroke = Paint()
      ..color = isWhite ? const Color(0xFF111111) : Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = isWhite ? 1.3 : 1.05
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, fill);
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(covariant _Board2DPiecePainter oldDelegate) =>
      oldDelegate.type != type || oldDelegate.side != side;
}

/// Builds clean geometric Staunton silhouettes normalized within [r].
Path _buildSilhouette(ChessPieceType type, Rect r) {
  final double l = r.left;
  final double t = r.top;
  final double w = r.width;
  final double h = r.height;
  final Path path = Path();

  switch (type) {
    case ChessPieceType.pawn:
      path.addOval(
        Rect.fromCircle(
          center: Offset(l + w * 0.5, t + h * 0.25),
          radius: w * 0.19,
        ),
      );
      path.moveTo(l + w * 0.34, t + h * 0.43);
      path.lineTo(l + w * 0.66, t + h * 0.43);
      path.lineTo(l + w * 0.60, t + h * 0.52);
      path.lineTo(l + w * 0.72, t + h * 0.80);
      path.lineTo(l + w * 0.28, t + h * 0.80);
      path.lineTo(l + w * 0.40, t + h * 0.52);
      path.close();
      path.addRect(Rect.fromLTWH(l + w * 0.18, t + h * 0.80, w * 0.64, h * 0.12));

    case ChessPieceType.rook:
      path.moveTo(l + w * 0.20, t + h * 0.16);
      path.lineTo(l + w * 0.33, t + h * 0.16);
      path.lineTo(l + w * 0.33, t + h * 0.26);
      path.lineTo(l + w * 0.43, t + h * 0.26);
      path.lineTo(l + w * 0.43, t + h * 0.16);
      path.lineTo(l + w * 0.57, t + h * 0.16);
      path.lineTo(l + w * 0.57, t + h * 0.26);
      path.lineTo(l + w * 0.67, t + h * 0.26);
      path.lineTo(l + w * 0.67, t + h * 0.16);
      path.lineTo(l + w * 0.80, t + h * 0.16);
      path.lineTo(l + w * 0.80, t + h * 0.34);
      path.lineTo(l + w * 0.68, t + h * 0.42);
      path.lineTo(l + w * 0.72, t + h * 0.80);
      path.lineTo(l + w * 0.28, t + h * 0.80);
      path.lineTo(l + w * 0.32, t + h * 0.42);
      path.lineTo(l + w * 0.20, t + h * 0.34);
      path.close();
      path.addRect(Rect.fromLTWH(l + w * 0.16, t + h * 0.80, w * 0.68, h * 0.13));

    case ChessPieceType.knight:
      path.moveTo(l + w * 0.26, t + h * 0.80);
      path.lineTo(l + w * 0.34, t + h * 0.56);
      path.lineTo(l + w * 0.20, t + h * 0.46);
      path.lineTo(l + w * 0.16, t + h * 0.36);
      path.lineTo(l + w * 0.36, t + h * 0.20);
      path.lineTo(l + w * 0.42, t + h * 0.10);
      path.lineTo(l + w * 0.52, t + h * 0.18);
      path.quadraticBezierTo(
        l + w * 0.84,
        t + h * 0.28,
        l + w * 0.76,
        t + h * 0.80,
      );
      path.close();
      path.addRect(Rect.fromLTWH(l + w * 0.16, t + h * 0.80, w * 0.68, h * 0.13));

    case ChessPieceType.bishop:
      path.addOval(
        Rect.fromCircle(
          center: Offset(l + w * 0.5, t + h * 0.13),
          radius: w * 0.08,
        ),
      );
      path.moveTo(l + w * 0.50, t + h * 0.20);
      path.quadraticBezierTo(
        l + w * 0.74,
        t + h * 0.38,
        l + w * 0.64,
        t + h * 0.55,
      );
      path.lineTo(l + w * 0.72, t + h * 0.80);
      path.lineTo(l + w * 0.28, t + h * 0.80);
      path.lineTo(l + w * 0.36, t + h * 0.55);
      path.quadraticBezierTo(
        l + w * 0.26,
        t + h * 0.38,
        l + w * 0.50,
        t + h * 0.20,
      );
      path.close();
      path.addRect(Rect.fromLTWH(l + w * 0.16, t + h * 0.80, w * 0.68, h * 0.13));

    case ChessPieceType.queen:
      path.moveTo(l + w * 0.24, t + h * 0.78);
      path.lineTo(l + w * 0.14, t + h * 0.28);
      path.lineTo(l + w * 0.34, t + h * 0.48);
      path.lineTo(l + w * 0.50, t + h * 0.16);
      path.lineTo(l + w * 0.66, t + h * 0.48);
      path.lineTo(l + w * 0.86, t + h * 0.28);
      path.lineTo(l + w * 0.76, t + h * 0.78);
      path.close();
      path.addRect(Rect.fromLTWH(l + w * 0.16, t + h * 0.80, w * 0.68, h * 0.13));

    case ChessPieceType.king:
      // Cross crown
      path.addRect(Rect.fromLTWH(l + w * 0.46, t + h * 0.05, w * 0.08, h * 0.18));
      path.addRect(Rect.fromLTWH(l + w * 0.38, t + h * 0.10, w * 0.24, h * 0.06));
      // Crown collar + flared body
      path.moveTo(l + w * 0.24, t + h * 0.30);
      path.lineTo(l + w * 0.76, t + h * 0.30);
      path.lineTo(l + w * 0.64, t + h * 0.50);
      path.lineTo(l + w * 0.72, t + h * 0.80);
      path.lineTo(l + w * 0.28, t + h * 0.80);
      path.lineTo(l + w * 0.36, t + h * 0.50);
      path.close();
      path.addRect(Rect.fromLTWH(l + w * 0.16, t + h * 0.80, w * 0.68, h * 0.13));
  }
  return path;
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
