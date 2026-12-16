import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Crisp monochrome sparkline / line chart with square or circle data nodes.
class SparklineChart extends StatelessWidget {
  const SparklineChart({
    super.key,
    required this.values,
    this.lineColor = Colors.white,
    this.fillUnder = false,
    this.showDots = true,
    this.height = 48,
    this.showGrid = false,
  });

  final List<double> values;
  final Color lineColor;
  final bool fillUnder;
  final bool showDots;
  final double height;
  final bool showGrid;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _SparklinePainter(
          values: values,
          lineColor: lineColor,
          fillUnder: fillUnder,
          showDots: showDots,
          showGrid: showGrid,
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({
    required this.values,
    required this.lineColor,
    required this.fillUnder,
    required this.showDots,
    required this.showGrid,
  });

  final List<double> values;
  final Color lineColor;
  final bool fillUnder;
  final bool showDots;
  final bool showGrid;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final double minV = values.reduce(math.min);
    final double maxV = values.reduce(math.max);
    final double range = (maxV - minV).abs() < 0.001 ? 1 : (maxV - minV);

    if (showGrid) {
      final Paint gridPaint = Paint()
        ..color = lineColor.withValues(alpha: 0.14)
        ..strokeWidth = 0.8;
      for (int i = 0; i <= 3; i++) {
        final double y = (size.height - 8) * (i / 3) + 4;
        canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
      }
    }

    final List<Offset> pts = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      final double x = (i / (values.length - 1)) * (size.width - 8) + 4;
      final double norm = (values[i] - minV) / range;
      final double y = size.height - 6 - norm * (size.height - 12);
      pts.add(Offset(x, y));
    }

    final Path linePath = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (int i = 1; i < pts.length; i++) {
      linePath.lineTo(pts[i].dx, pts[i].dy);
    }

    if (fillUnder) {
      final Path area = Path.from(linePath)
        ..lineTo(pts.last.dx, size.height)
        ..lineTo(pts.first.dx, size.height)
        ..close();
      canvas.drawPath(
        area,
        Paint()..color = lineColor.withValues(alpha: 0.12),
      );
    }

    canvas.drawPath(
      linePath,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    if (showDots) {
      final Paint dotPaint = Paint()..color = lineColor;
      for (final Offset pt in pts) {
        canvas.drawCircle(pt, 2.4, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.lineColor != lineColor;
}

/// Circular ring gauge used on Analytics Win Rate & Performance Overall Accuracy.
class BrutalistRingGauge extends StatelessWidget {
  const BrutalistRingGauge({
    super.key,
    required this.percent,
    required this.centerText,
    this.size = 78,
    this.strokeWidth = 6,
    this.activeColor,
    this.trackColor,
    this.textColor,
  });

  final double percent;
  final String centerText;
  final double size;
  final double strokeWidth;
  final Color? activeColor;
  final Color? trackColor;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _RingPainter(
              percent: percent.clamp(0.0, 1.0),
              strokeWidth: strokeWidth,
              activeColor: activeColor ?? p.textPrimary,
              trackColor: trackColor ?? p.border,
            ),
          ),
          Text(
            centerText,
            style: AppTypography.body(
              size: size * 0.21,
              weight: 700,
              tabular: true,
              color: textColor ?? p.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.percent,
    required this.strokeWidth,
    required this.activeColor,
    required this.trackColor,
  });

  final double percent;
  final double strokeWidth;
  final Color activeColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = (size.width - strokeWidth) / 2;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -math.pi / 2,
      math.pi * 2 * percent,
      false,
      Paint()
        ..color = activeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.percent != percent || oldDelegate.activeColor != activeColor;
}

/// Monochrome circular player avatar with initials and optional online indicator.
class PlayerAvatar extends StatelessWidget {
  const PlayerAvatar({
    super.key,
    required this.initials,
    this.size = 38,
    this.online = false,
    this.inverted = false,
  });

  final String initials;
  final double size;
  final bool online;
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: inverted ? p.surface : p.invertedFill,
            border: Border.all(color: p.strongBorder, width: 1),
          ),
          child: Text(
            initials,
            style: AppTypography.body(
              size: size * 0.34,
              weight: 700,
              color: inverted ? p.textPrimary : p.invertedText,
            ),
          ),
        ),
        if (online)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: p.positive,
                border: Border.all(color: p.surface, width: 1.5),
              ),
            ),
          ),
      ],
    );
  }
}
