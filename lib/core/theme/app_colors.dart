import 'package:flutter/material.dart';

/// Centralized color tokens for the Neo-Brutalist Strategic Chess design system.
///
/// Supports both Light Mode (stark white surfaces with sharp jet-black accents)
/// and Dark Mode (deep obsidian surfaces with crisp high-contrast white/silver accents).
abstract final class AppColors {
  // Base monochrome primitives
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color offWhite = Color(0xFFF8F8F8);
  static const Color softGray = Color(0xFFF1F1F1);
  static const Color pureBlack = Color(0xFF000000);
  static const Color jetBlack = Color(0xFF0A0A0A);
  static const Color darkSurface = Color(0xFF141414);
  static const Color darkElevated = Color(0xFF1E1E1E);

  // Neutral grays
  static const Color lightBorder = Color(0xFFE0E0E0);
  static const Color lightStrongBorder = Color(0xFF111111);
  static const Color darkBorder = Color(0xFF2B2B2B);
  static const Color darkStrongBorder = Color(0xFFEAEAEA);

  static const Color textPrimaryLight = Color(0xFF0A0A0A);
  static const Color textSecondaryLight = Color(0xFF6B6B6B);
  static const Color textMutedLight = Color(0xFF9A9A9A);

  static const Color textPrimaryDark = Color(0xFFF7F7F7);
  static const Color textSecondaryDark = Color(0xFFA3A3A3);
  static const Color textMutedDark = Color(0xFF6F6F6F);

  // Semantic & chess evaluation accents (used sparingly per Dribbble spec)
  static const Color emerald = Color(0xFF16A34A);
  static const Color emeraldBright = Color(0xFF22C55E);
  static const Color crimson = Color(0xFFDC2626);
  static const Color crimsonBright = Color(0xFFEF4444);
  static const Color royalBlue = Color(0xFF2563EB);
  static const Color amber = Color(0xFFD97706);
  static const Color orange = Color(0xFFEA580C);

  // Medal & rank accents
  static const Color gold = Color(0xFFD4AF37);
  static const Color silver = Color(0xFFA3A3A3);
  static const Color bronze = Color(0xFFB45309);

  // Board theme colors
  static const Color classicLightSquare = Color(0xFFFFFFFF);
  static const Color classicDarkSquare = Color(0xFF111111);

  static const Color woodLightSquare = Color(0xFFF0D9B5);
  static const Color woodDarkSquare = Color(0xFFB58863);

  static const Color slateLightSquare = Color(0xFFE2E8F0);
  static const Color slateDarkSquare = Color(0xFF475569);

  static const Color tournamentLightSquare = Color(0xFFEEEED2);
  static const Color tournamentDarkSquare = Color(0xFF769656);

  static const Color marbleLightSquare = Color(0xFFECECEC);
  static const Color marbleDarkSquare = Color(0xFF9A9A9A);

  static const Color walnutLightSquare = Color(0xFFDDB989);
  static const Color walnutDarkSquare = Color(0xFF7A4B2A);

  static const Color oceanLightSquare = Color(0xFFDCEFF2);
  static const Color oceanDarkSquare = Color(0xFF3D8796);

  static const Color coralLightSquare = Color(0xFFF9E4D6);
  static const Color coralDarkSquare = Color(0xFFD47A68);

  static const Color purpleLightSquare = Color(0xFFEAE1F4);
  static const Color purpleDarkSquare = Color(0xFF8B68B0);

  static const Color nightLightSquare = Color(0xFF6B7280);
  static const Color nightDarkSquare = Color(0xFF283041);

  // Move selection / highlight overlays
  static const Color boardHighlight = Color(0x5522C55E);
  static const Color boardLastMove = Color(0x44D4AF37);
  static const Color boardCheck = Color(0x66DC2626);
}

/// Theme-aware semantic color palette attached via [ThemeExtension].
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceSecondary,
    required this.heroBackground,
    required this.heroTextPrimary,
    required this.heroTextSecondary,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.border,
    required this.strongBorder,
    required this.invertedFill,
    required this.invertedText,
    required this.navBarBackground,
    required this.navActiveFill,
    required this.navActiveIcon,
    required this.navInactiveIcon,
    required this.positive,
    required this.negative,
    required this.info,
    required this.warning,
    required this.gold,
    required this.silver,
    required this.bronze,
    required this.isDark,
  });

  final Color background;
  final Color surface;
  final Color surfaceSecondary;
  final Color heroBackground;
  final Color heroTextPrimary;
  final Color heroTextSecondary;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color border;
  final Color strongBorder;
  final Color invertedFill;
  final Color invertedText;
  final Color navBarBackground;
  final Color navActiveFill;
  final Color navActiveIcon;
  final Color navInactiveIcon;
  final Color positive;
  final Color negative;
  final Color info;
  final Color warning;
  final Color gold;
  final Color silver;
  final Color bronze;
  final bool isDark;

  static const AppPalette light = AppPalette(
    background: AppColors.pureWhite,
    surface: AppColors.pureWhite,
    surfaceSecondary: AppColors.offWhite,
    heroBackground: AppColors.jetBlack,
    heroTextPrimary: AppColors.pureWhite,
    heroTextSecondary: Color(0xFFB3B3B3),
    textPrimary: AppColors.textPrimaryLight,
    textSecondary: AppColors.textSecondaryLight,
    textMuted: AppColors.textMutedLight,
    border: AppColors.lightBorder,
    strongBorder: AppColors.lightStrongBorder,
    invertedFill: AppColors.jetBlack,
    invertedText: AppColors.pureWhite,
    navBarBackground: AppColors.pureWhite,
    navActiveFill: AppColors.jetBlack,
    navActiveIcon: AppColors.pureWhite,
    navInactiveIcon: AppColors.textPrimaryLight,
    positive: AppColors.emerald,
    negative: AppColors.crimson,
    info: AppColors.royalBlue,
    warning: AppColors.amber,
    gold: AppColors.gold,
    silver: AppColors.silver,
    bronze: AppColors.bronze,
    isDark: false,
  );

  static const AppPalette dark = AppPalette(
    background: AppColors.jetBlack,
    surface: AppColors.darkSurface,
    surfaceSecondary: AppColors.darkElevated,
    heroBackground: AppColors.pureBlack,
    heroTextPrimary: AppColors.pureWhite,
    heroTextSecondary: AppColors.textSecondaryDark,
    textPrimary: AppColors.textPrimaryDark,
    textSecondary: AppColors.textSecondaryDark,
    textMuted: AppColors.textMutedDark,
    border: AppColors.darkBorder,
    strongBorder: AppColors.darkStrongBorder,
    invertedFill: AppColors.pureWhite,
    invertedText: AppColors.jetBlack,
    navBarBackground: AppColors.darkSurface,
    navActiveFill: AppColors.pureWhite,
    navActiveIcon: AppColors.jetBlack,
    navInactiveIcon: AppColors.textPrimaryDark,
    positive: AppColors.emeraldBright,
    negative: AppColors.crimsonBright,
    info: Color(0xFF3B82F6),
    warning: Color(0xFFF59E0B),
    gold: AppColors.gold,
    silver: Color(0xFFD4D4D4),
    bronze: Color(0xFFD97706),
    isDark: true,
  );

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceSecondary,
    Color? heroBackground,
    Color? heroTextPrimary,
    Color? heroTextSecondary,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? border,
    Color? strongBorder,
    Color? invertedFill,
    Color? invertedText,
    Color? navBarBackground,
    Color? navActiveFill,
    Color? navActiveIcon,
    Color? navInactiveIcon,
    Color? positive,
    Color? negative,
    Color? info,
    Color? warning,
    Color? gold,
    Color? silver,
    Color? bronze,
    bool? isDark,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceSecondary: surfaceSecondary ?? this.surfaceSecondary,
      heroBackground: heroBackground ?? this.heroBackground,
      heroTextPrimary: heroTextPrimary ?? this.heroTextPrimary,
      heroTextSecondary: heroTextSecondary ?? this.heroTextSecondary,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      border: border ?? this.border,
      strongBorder: strongBorder ?? this.strongBorder,
      invertedFill: invertedFill ?? this.invertedFill,
      invertedText: invertedText ?? this.invertedText,
      navBarBackground: navBarBackground ?? this.navBarBackground,
      navActiveFill: navActiveFill ?? this.navActiveFill,
      navActiveIcon: navActiveIcon ?? this.navActiveIcon,
      navInactiveIcon: navInactiveIcon ?? this.navInactiveIcon,
      positive: positive ?? this.positive,
      negative: negative ?? this.negative,
      info: info ?? this.info,
      warning: warning ?? this.warning,
      gold: gold ?? this.gold,
      silver: silver ?? this.silver,
      bronze: bronze ?? this.bronze,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSecondary: Color.lerp(
        surfaceSecondary,
        other.surfaceSecondary,
        t,
      )!,
      heroBackground: Color.lerp(heroBackground, other.heroBackground, t)!,
      heroTextPrimary: Color.lerp(heroTextPrimary, other.heroTextPrimary, t)!,
      heroTextSecondary: Color.lerp(
        heroTextSecondary,
        other.heroTextSecondary,
        t,
      )!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      strongBorder: Color.lerp(strongBorder, other.strongBorder, t)!,
      invertedFill: Color.lerp(invertedFill, other.invertedFill, t)!,
      invertedText: Color.lerp(invertedText, other.invertedText, t)!,
      navBarBackground: Color.lerp(
        navBarBackground,
        other.navBarBackground,
        t,
      )!,
      navActiveFill: Color.lerp(navActiveFill, other.navActiveFill, t)!,
      navActiveIcon: Color.lerp(navActiveIcon, other.navActiveIcon, t)!,
      navInactiveIcon: Color.lerp(navInactiveIcon, other.navInactiveIcon, t)!,
      positive: Color.lerp(positive, other.positive, t)!,
      negative: Color.lerp(negative, other.negative, t)!,
      info: Color.lerp(info, other.info, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      silver: Color.lerp(silver, other.silver, t)!,
      bronze: Color.lerp(bronze, other.bronze, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
