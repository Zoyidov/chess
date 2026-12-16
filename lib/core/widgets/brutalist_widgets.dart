import 'package:flutter/material.dart';

import '../localization/app_strings.dart';
import '../state/app_settings.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Signature 3-square pixel ornament seen on Splash, Choose Experience, and Auth footers.
class ThreeSquareMark extends StatelessWidget {
  const ThreeSquareMark({super.key, this.color, this.squareSize = 7});

  final Color? color;
  final double squareSize;

  @override
  Widget build(BuildContext context) {
    final Color c = color ?? context.palette.textPrimary;
    return SizedBox(
      width: squareSize * 2 + 1,
      height: squareSize * 2 + 1,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            child: Container(width: squareSize, height: squareSize, color: c),
          ),
          Positioned(
            right: 0,
            top: squareSize * 0.55,
            child: Container(width: squareSize, height: squareSize, color: c),
          ),
          Positioned(
            left: 0,
            bottom: 0,
            child: Container(width: squareSize, height: squareSize, color: c),
          ),
        ],
      ),
    );
  }
}

/// 3x3 dotted square grid icon used across almost every header in the Dribbble design.
class BrutalistGridIcon extends StatelessWidget {
  const BrutalistGridIcon({super.key, this.color, this.size = 18});

  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final Color c = color ?? context.palette.textPrimary;
    final double dot = size / 5.5;
    return SizedBox(
      width: size,
      height: size,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(
          3,
          (_) => Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              3,
              (_) => Container(width: dot, height: dot, color: c),
            ),
          ),
        ),
      ),
    );
  }
}

/// Crowned chess piece brand logo shown top-left on Splash, Dashboard, Academy, and Puzzles.
class BrandHeaderLogo extends StatelessWidget {
  const BrandHeaderLogo({
    super.key,
    required this.line1,
    required this.line2,
    this.foregroundColor,
  });

  final String line1;
  final String line2;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final Color fg = foregroundColor ?? context.palette.textPrimary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: const Size(24, 24),
          painter: _CrownBrandPainter(color: fg),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              line1,
              style: AppTypography.body(
                size: 10,
                weight: 700,
                height: 1.0,
                letterSpacing: 1.2,
                color: fg,
              ),
            ),
            Text(
              line2,
              style: AppTypography.body(
                size: 10,
                weight: 700,
                height: 1.05,
                letterSpacing: 1.2,
                color: fg,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CrownBrandPainter extends CustomPainter {
  const _CrownBrandPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final double w = size.width;
    final double h = size.height;

    final Path path = Path()
      ..moveTo(w * 0.16, h * 0.70)
      ..lineTo(w * 0.10, h * 0.25)
      ..lineTo(w * 0.34, h * 0.48)
      ..lineTo(w * 0.50, h * 0.16)
      ..lineTo(w * 0.66, h * 0.48)
      ..lineTo(w * 0.90, h * 0.25)
      ..lineTo(w * 0.84, h * 0.70)
      ..close();
    canvas.drawPath(path, paint);

    canvas.drawRect(
      Rect.fromLTWH(w * 0.16, h * 0.76, w * 0.68, h * 0.12),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _CrownBrandPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Opens a quick modal sheet allowing immediate language (`uz`/`ru`/`en`) and theme switching.
void showQuickSystemMenu(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: context.palette.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
    builder: (ctx) {
      final p = ctx.palette;
      final s = ctx.strings;
      final settings = ctx.settings;
      return AnimatedBuilder(
        animation: settings,
        builder: (context, _) {
          return SafeArea(
            child: Container(
              decoration: BoxDecoration(
                color: p.surface,
                border: Border(
                  top: BorderSide(color: p.strongBorder, width: 1.5),
                ),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        s.languageLabel,
                        style: AppTypography.display(
                          size: 22,
                          color: p.textPrimary,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(Icons.close, color: p.textPrimary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: AppLocale.values.map((loc) {
                      final bool active = settings.locale == loc;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: loc == AppLocale.en ? 0 : 8,
                          ),
                          child: InkWell(
                            onTap: () => settings.setLocale(loc),
                            child: Container(
                              height: 44,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: active ? p.invertedFill : p.surface,
                                border: Border.all(
                                  color: active ? p.invertedFill : p.border,
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                '${loc.shortLabel} · ${loc.nativeName}',
                                style: AppTypography.body(
                                  size: 12,
                                  weight: 600,
                                  color: active
                                      ? p.invertedText
                                      : p.textPrimary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: p.border, width: 1),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              settings.isDarkMode
                                  ? Icons.dark_mode_outlined
                                  : Icons.light_mode_outlined,
                              size: 20,
                              color: p.textPrimary,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              s.darkMode,
                              style: AppTypography.body(
                                size: 14,
                                weight: 500,
                                color: p.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        Switch.adaptive(
                          value: settings.isDarkMode,
                          onChanged: settings.setDarkMode,
                          activeTrackColor: p.invertedFill,
                          activeThumbColor: p.invertedText,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

/// Top header bar matching the Dribbble screens: `<` / title / right grid or `⋮`.
class BrutalistTopBar extends StatelessWidget {
  const BrutalistTopBar({
    super.key,
    this.title,
    this.leftWidget,
    this.showBack = true,
    this.onBack,
    this.trailing,
    this.showDivider = true,
    this.darkBar = false,
  });

  final String? title;
  final Widget? leftWidget;
  final bool showBack;
  final VoidCallback? onBack;
  final Widget? trailing;
  final bool showDivider;
  final bool darkBar;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final Color bg = darkBar ? AppColors.jetBlack : p.background;
    final Color fg = darkBar ? AppColors.pureWhite : p.textPrimary;

    return Container(
      color: bg,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                if (leftWidget != null)
                  leftWidget!
                else if (showBack)
                  InkWell(
                    onTap: onBack ?? () => Navigator.of(context).maybePop(),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(Icons.chevron_left, size: 26, color: fg),
                    ),
                  )
                else
                  const SizedBox(width: 34),
                if (title != null)
                  Expanded(
                    child: Text(
                      title!,
                      textAlign: leftWidget != null
                          ? TextAlign.left
                          : TextAlign.center,
                      style: AppTypography.body(
                        size: 13,
                        weight: 600,
                        letterSpacing: 1.4,
                        color: fg,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  )
                else
                  const Spacer(),
                trailing ??
                    InkWell(
                      onTap: () => showQuickSystemMenu(context),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: BrutalistGridIcon(color: fg),
                      ),
                    ),
              ],
            ),
          ),
          if (showDivider)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              height: 1,
              color: darkBar ? AppColors.darkBorder : p.border,
            ),
        ],
      ),
    );
  }
}

/// Sharp-cornered primary or outline button matching Dribbble CTA styles.
class BrutalistButton extends StatelessWidget {
  const BrutalistButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.outlined = false,
    this.invertedOnDark = false,
    this.showArrow = true,
    this.trailingIcon,
    this.leadingWidget,
    this.height = 48,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool outlined;
  final bool invertedOnDark;
  final bool showArrow;
  final IconData? trailingIcon;
  final Widget? leadingWidget;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final Color fill = outlined
        ? Colors.transparent
        : (invertedOnDark ? AppColors.pureWhite : p.invertedFill);
    final Color fg = outlined
        ? (invertedOnDark ? AppColors.pureWhite : p.textPrimary)
        : (invertedOnDark ? AppColors.jetBlack : p.invertedText);
    final Color borderColor = invertedOnDark
        ? AppColors.pureWhite
        : (outlined ? p.strongBorder : p.invertedFill);

    return Material(
      color: fill,
      child: InkWell(
        onTap: onPressed,
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            border: Border.all(color: borderColor, width: 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (leadingWidget != null) ...[
                leadingWidget!,
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  label,
                  textAlign: leadingWidget != null
                      ? TextAlign.left
                      : (showArrow || trailingIcon != null
                            ? TextAlign.center
                            : TextAlign.center),
                  style: AppTypography.body(
                    size: 12,
                    weight: 600,
                    letterSpacing: 1.0,
                    color: fg,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (trailingIcon != null)
                Icon(trailingIcon, size: 18, color: fg)
              else if (showArrow)
                Icon(Icons.arrow_forward, size: 17, color: fg),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sharp-cornered rectangular card with optional inverted black surface.
class BrutalistCard extends StatelessWidget {
  const BrutalistCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.inverted = false,
    this.strongBorder = false,
    this.backgroundColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool inverted;
  final bool strongBorder;
  final Color? backgroundColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final Color bg =
        backgroundColor ?? (inverted ? p.heroBackground : p.surface);
    final Color borderColor = inverted
        ? (p.isDark ? AppColors.darkBorder : p.heroBackground)
        : (strongBorder ? p.strongBorder : p.border);

    return Material(
      color: bg,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            border: Border.all(color: borderColor, width: 1),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Rectangular form input with uppercase label above, matching Sign In / Sign Up screens.
class BrutalistTextField extends StatefulWidget {
  const BrutalistTextField({
    super.key,
    required this.label,
    required this.hint,
    this.controller,
    this.obscureText = false,
    this.keyboardType,
  });

  final String label;
  final String hint;
  final TextEditingController? controller;
  final bool obscureText;
  final TextInputType? keyboardType;

  @override
  State<BrutalistTextField> createState() => _BrutalistTextFieldState();
}

class _BrutalistTextFieldState extends State<BrutalistTextField> {
  late bool _obscure = widget.obscureText;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppTypography.body(
            size: 11,
            weight: 600,
            letterSpacing: 0.8,
            color: p.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: widget.controller,
          obscureText: _obscure,
          keyboardType: widget.keyboardType,
          style: AppTypography.body(size: 13, color: p.textPrimary),
          decoration: InputDecoration(
            hintText: widget.hint,
            suffixIcon: widget.obscureText
                ? IconButton(
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 18,
                      color: p.textSecondary,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

/// Discrete horizontal square meter (e.g. 2/3 experience level or 5/5 AI difficulty).
class SquareLevelMeter extends StatelessWidget {
  const SquareLevelMeter({
    super.key,
    required this.filledCount,
    required this.totalCount,
    this.inverted = false,
    this.size = 7,
  });

  final int filledCount;
  final int totalCount;
  final bool inverted;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final Color activeColor = inverted ? p.heroTextPrimary : p.textPrimary;
    final Color borderColor = inverted ? p.heroTextSecondary : p.textSecondary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(totalCount, (index) {
        final bool filled = index < filledCount;
        return Container(
          width: size,
          height: size,
          margin: EdgeInsets.only(right: index == totalCount - 1 ? 0 : 3),
          decoration: BoxDecoration(
            color: filled ? activeColor : Colors.transparent,
            border: Border.all(
              color: filled ? activeColor : borderColor,
              width: 1,
            ),
          ),
        );
      }),
    );
  }
}

/// 5-tab bottom navigation bar with a solid inverted black (or white in dark mode) active square.
class BrutalistBottomNav extends StatelessWidget {
  const BrutalistBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final List<({IconData icon, String label})> items = [
      (icon: Icons.home_outlined, label: s.navHome),
      (icon: Icons.extension_outlined, label: s.navPuzzles),
      (icon: Icons.bar_chart_outlined, label: s.navAnalytics),
      (icon: Icons.groups_outlined, label: s.navSocial),
      (icon: Icons.person_outline, label: s.navProfile),
    ];

    return Container(
      decoration: BoxDecoration(
        color: p.navBarBackground,
        border: Border(top: BorderSide(color: p.border, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: List.generate(items.length, (i) {
              final bool active = i == currentIndex;
              return Expanded(
                child: InkWell(
                  onTap: () => onTap(i),
                  child: Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: 52,
                      height: 46,
                      color: active ? p.navActiveFill : Colors.transparent,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            items[i].icon,
                            size: 20,
                            color: active ? p.navActiveIcon : p.navInactiveIcon,
                          ),
                          if (active) ...[
                            const SizedBox(height: 2),
                            Text(
                              items[i].label,
                              style: AppTypography.body(
                                size: 9,
                                weight: 600,
                                height: 1.0,
                                color: p.navActiveIcon,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
