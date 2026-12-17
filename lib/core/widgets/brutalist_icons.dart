import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Glyphs drawn for this app: straight lines, square ends, sharp corners.
enum BrutalGlyph {
  flag,
  draw,
  flip,
  moves,
  menu,
  undo,
  newGame,
  analysis,
  leave,
  close,
  trash,
  download,
  swords,
  removeUser,
  more,
  home,
  puzzle,
  people,
  user,
  bulb,
  reset,
  board,
}

class BrutalIcon extends StatelessWidget {
  const BrutalIcon(this.glyph, {super.key, this.size = 22, this.color});

  final BrutalGlyph glyph;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _GlyphPainter(
      glyph,
      color ?? IconTheme.of(context).color ?? context.palette.textPrimary,
    ),
  );
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.glyph, this.color);

  final BrutalGlyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final Paint line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter;
    final Paint fill = Paint()..color = color;

    void path(List<double> xy, {bool close = false, bool solid = false}) {
      final Path p = Path()..moveTo(xy[0], xy[1]);
      for (int i = 2; i < xy.length; i += 2) {
        p.lineTo(xy[i], xy[i + 1]);
      }
      if (close || solid) p.close();
      canvas.drawPath(p, solid ? fill : line);
    }

    void box(double x, double y, double w, double h, {bool solid = true}) =>
        canvas.drawRect(Rect.fromLTWH(x, y, w, h), solid ? fill : line);

    switch (glyph) {
      case BrutalGlyph.flag:
        path(const [5, 3, 5, 21]);
        path(const [5, 3, 20, 3, 16, 8, 20, 13, 5, 13], solid: true);
      case BrutalGlyph.draw:
        box(3, 3, 18, 18, solid: false);
        box(7, 8, 10, 2.6);
        box(7, 13.4, 10, 2.6);
      case BrutalGlyph.flip:
        path(const [7.5, 20, 7.5, 6]);
        path(const [2.5, 9, 7.5, 2.5, 12.5, 9], solid: true);
        path(const [16.5, 4, 16.5, 18]);
        path(const [11.5, 15, 16.5, 21.5, 21.5, 15], solid: true);
      case BrutalGlyph.moves:
        for (final double y in const [3.5, 10, 16.5]) {
          box(3, y, 4, 4);
          box(10, y + 0.9, 11, 2.2);
        }
      case BrutalGlyph.menu:
        box(3, 4.5, 18, 2.8);
        box(3, 10.6, 12, 2.8);
        box(3, 16.7, 18, 2.8);
      case BrutalGlyph.undo:
        path(const [9, 8, 20, 8, 20, 18, 7, 18]);
        path(const [10, 2.5, 10, 13.5, 3, 8], solid: true);
      case BrutalGlyph.board:
        box(3, 3, 18, 18, solid: false);
        box(3, 3, 9, 9);
        box(12, 12, 9, 9);
      case BrutalGlyph.newGame:
        box(3, 3, 18, 18, solid: false);
        box(10.8, 7, 2.4, 10);
        box(7, 10.8, 10, 2.4);
      case BrutalGlyph.analysis:
        box(3, 13, 4.5, 8);
        box(9.75, 8, 4.5, 13);
        box(16.5, 3, 4.5, 18);
      case BrutalGlyph.leave:
        path(const [12, 4, 4, 4, 4, 20, 12, 20]);
        path(const [10, 12, 17, 12]);
        path(const [15, 6.5, 21.5, 12, 15, 17.5], solid: true);
      case BrutalGlyph.close:
        path(const [5, 5, 19, 19]);
        path(const [19, 5, 5, 19]);
      case BrutalGlyph.trash:
        box(3, 5, 18, 2.4);
        box(9, 2, 6, 3);
        path(const [5.5, 8, 6.5, 21, 17.5, 21, 18.5, 8]);
        path(const [10, 11.5, 10, 17.5]);
        path(const [14, 11.5, 14, 17.5]);
      case BrutalGlyph.download:
        path(const [12, 3, 12, 10]);
        path(const [6, 9, 18, 9, 12, 16], solid: true);
        path(const [3.5, 16, 3.5, 20.5, 20.5, 20.5, 20.5, 16]);
      case BrutalGlyph.swords:
        path(const [4, 4, 17, 17]);
        path(const [20, 4, 7, 17]);
        path(const [13, 20, 20, 13]);
        path(const [4, 13, 11, 20]);
        box(18, 18, 3.4, 3.4);
        box(2.6, 18, 3.4, 3.4);
      case BrutalGlyph.removeUser:
        box(5, 3, 8, 8);
        path(const [2, 21, 2, 14, 16, 14, 16, 21], solid: true);
        box(16, 6, 7, 2.6);
      case BrutalGlyph.more:
        for (final double y in const [3, 10, 17]) {
          box(10, y, 4, 4);
        }
      case BrutalGlyph.home:
        path(const [2.5, 11.5, 12, 3, 21.5, 11.5]);
        path(const [5, 11, 5, 21, 19, 21, 19, 11]);
        box(10, 14.5, 4, 6.5);
      case BrutalGlyph.puzzle:
        box(3, 3, 8.4, 8.4);
        box(12.6, 12.6, 8.4, 8.4);
        path(const [13.7, 4.1, 19.9, 4.1, 19.9, 10.3, 13.7, 10.3], close: true);
        path(const [4.1, 13.7, 10.3, 13.7, 10.3, 19.9, 4.1, 19.9], close: true);
      case BrutalGlyph.people:
        box(4, 4, 6.5, 6.5);
        path(const [1.5, 20.5, 1.5, 13, 13, 13, 13, 20.5], solid: true);
        path(const [14.5, 5.1, 19, 5.1, 19, 9.6, 14.5, 9.6], close: true);
        path(const [16.5, 14.1, 21.4, 14.1, 21.4, 19.4, 16.5, 19.4]);
      case BrutalGlyph.user:
        box(7.5, 3, 9, 8);
        path(const [3, 21, 3, 14, 21, 14, 21, 21], solid: true);
      case BrutalGlyph.bulb:
        path(const [
          5.5,
          3.5,
          18.5,
          3.5,
          18.5,
          10.5,
          15,
          15,
          9,
          15,
          5.5,
          10.5,
        ], close: true);
        box(8, 17.2, 8, 2.2);
        box(9.5, 20.4, 5, 2);
      case BrutalGlyph.reset:
        path(const [14, 4.5, 4.5, 4.5, 4.5, 19.5, 19.5, 19.5, 19.5, 11]);
        path(const [13, 0.5, 13, 8.5, 20, 4.5], solid: true);
    }
  }

  @override
  bool shouldRepaint(covariant _GlyphPainter old) =>
      old.glyph != glyph || old.color != color;
}

/// The glyph on a solid square, used beside titles and menu rows.
class BrutalIconTile extends StatelessWidget {
  const BrutalIconTile(
    this.glyph, {
    super.key,
    this.size = 40,
    this.fill,
    this.color,
  });

  final BrutalGlyph glyph;
  final double size;
  final Color? fill;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      color: fill ?? p.invertedFill,
      child: BrutalIcon(
        glyph,
        size: math.max(12, size * 0.48),
        color: color ?? p.invertedText,
      ),
    );
  }
}
