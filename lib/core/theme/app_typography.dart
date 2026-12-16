import 'package:flutter/material.dart';

/// Typography styles matching the Neo-Brutalist condensed display + geometric UI hierarchy.
abstract final class AppTypography {
  static const String displayFont = 'BebasNeue';
  static const List<String> displayFallback = <String>['Oswald', 'sans-serif'];
  static const String bodyFont = 'Inter';

  static TextStyle display({
    required double size,
    Color? color,
    double height = 0.96,
    double letterSpacing = 0.4,
  }) {
    return TextStyle(
      fontFamily: displayFont,
      fontFamilyFallback: displayFallback,
      fontSize: size,
      height: height,
      letterSpacing: letterSpacing,
      fontWeight: FontWeight.w700,
      fontVariations: const <FontVariation>[FontVariation.weight(700)],
      color: color,
    );
  }

  static TextStyle body({
    required double size,
    Color? color,
    double weight = 400,
    double height = 1.35,
    double letterSpacing = 0,
    bool tabular = false,
  }) {
    final FontWeight fontWeight = switch (weight) {
      >= 700 => FontWeight.w700,
      >= 600 => FontWeight.w600,
      >= 500 => FontWeight.w500,
      _ => FontWeight.w400,
    };
    return TextStyle(
      fontFamily: bodyFont,
      fontSize: size,
      height: height,
      letterSpacing: letterSpacing,
      fontWeight: fontWeight,
      fontVariations: <FontVariation>[FontVariation.weight(weight)],
      fontFeatures: tabular
          ? const <FontFeature>[FontFeature.tabularFigures()]
          : null,
      color: color,
    );
  }
}
