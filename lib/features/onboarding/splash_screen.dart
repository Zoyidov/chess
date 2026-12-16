import 'package:flutter/material.dart';

import '../../core/localization/app_strings.dart';
import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../../core/widgets/chess_artwork.dart';
import 'welcome_screen.dart';

/// Slide 1 — Screen 1: Stark black Neo-Brutalist Splash Screen matching Dribbble 1:1.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final settings = context.settings;

    return Scaffold(
      backgroundColor: AppColors.pureBlack,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top bar: Crown logo + STRATEGIC CHESS | quick lang switcher + 3x3 grid
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  BrandHeaderLogo(
                    line1: s.brandLine1,
                    line2: s.brandLine2,
                    foregroundColor: AppColors.pureWhite,
                  ),
                  Row(
                    children: [
                      // Subtle inline UZ / RU / EN switcher right on splash
                      ...AppLocale.values.map((loc) {
                        final bool active = settings.locale == loc;
                        return InkWell(
                          onTap: () => settings.setLocale(loc),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 3,
                            ),
                            margin: const EdgeInsets.only(right: 4),
                            decoration: BoxDecoration(
                              color: active
                                  ? AppColors.pureWhite
                                  : Colors.transparent,
                              border: Border.all(
                                color: active
                                    ? AppColors.pureWhite
                                    : Colors.white24,
                                width: 1,
                              ),
                            ),
                            child: Text(
                              loc.shortLabel,
                              style: AppTypography.body(
                                size: 9,
                                weight: 700,
                                color: active
                                    ? AppColors.pureBlack
                                    : Colors.white70,
                              ),
                            ),
                          ),
                        );
                      }),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: () => showQuickSystemMenu(context),
                        child: const Padding(
                          padding: EdgeInsets.all(4),
                          child: BrutalistGridIcon(color: AppColors.pureWhite),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Giant condensed CHESS headline
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  s.splashTitle,
                  style: AppTypography.display(
                    size: 136,
                    height: 0.88,
                    letterSpacing: 1.5,
                    color: AppColors.pureWhite,
                  ),
                ),
              ),
            ),

            // Middle editorial area: left manifesto + right sculpted black king over perspective board
            Expanded(
              child: Stack(
                children: [
                  // Bottom perspective checkerboard fading into black
                  const Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: PerspectiveChessboardStrip(
                      height: 150,
                      fadeTop: true,
                    ),
                  ),

                  // Sculpted Black King positioned right-center standing on the checkerboard
                  const Positioned(
                    right: 22,
                    bottom: 42,
                    child: SculptedChessPiece(
                      type: ChessPieceType.king,
                      side: PieceSide.black,
                      size: 180,
                      rimColor: Colors.white54,
                    ),
                  ),

                  // Left-aligned brutalist copy + horizontal rule + 3-square pixel ornament
                  Positioned(
                    left: 20,
                    top: 12,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.splashMotto,
                          style: AppTypography.body(
                            size: 16,
                            weight: 300,
                            height: 1.25,
                            letterSpacing: 0.5,
                            color: AppColors.pureWhite,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          s.splashSubMotto,
                          style: AppTypography.body(
                            size: 11,
                            weight: 400,
                            height: 1.35,
                            color: const Color(0xFFB3B3B3),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          width: 44,
                          height: 1,
                          color: Colors.white38,
                        ),
                        const SizedBox(height: 36),
                        const ThreeSquareMark(
                          color: AppColors.pureWhite,
                          squareSize: 8,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Bottom CTA: White rectangular button with right arrow
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: BrutalistButton(
                label: s.startYourJourney,
                invertedOnDark: true,
                height: 52,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const WelcomeScreen(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
