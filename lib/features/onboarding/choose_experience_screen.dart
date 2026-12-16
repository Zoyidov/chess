import 'package:flutter/material.dart';

import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../../core/widgets/chess_artwork.dart';
import '../auth/auth_screens.dart';

/// Slide 1 — Screen 3: Choose Your Experience (`BEGINNER`, `INTERMEDIATE`, `PROFESSIONAL`).
class ChooseExperienceScreen extends StatelessWidget {
  const ChooseExperienceScreen({super.key});

  void _continueToAuth(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const SignInScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final settings = context.settings;

    final List<
        ({
          ExperienceLevel level,
          String title,
          String desc,
          ChessPieceType piece,
          int meter,
        })> options = [
      (
        level: ExperienceLevel.beginner,
        title: s.beginner,
        desc: s.beginnerDesc,
        piece: ChessPieceType.pawn,
        meter: 1,
      ),
      (
        level: ExperienceLevel.intermediate,
        title: s.intermediate,
        desc: s.intermediateDesc,
        piece: ChessPieceType.knight,
        meter: 2,
      ),
      (
        level: ExperienceLevel.professional,
        title: s.professional,
        desc: s.professionalDesc,
        piece: ChessPieceType.rook,
        meter: 3,
      ),
    ];

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const BrutalistTopBar(showBack: true),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.chooseExperienceTitle,
                      style: AppTypography.display(
                        size: 44,
                        height: 0.94,
                        color: p.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s.chooseExperienceSubtitle,
                      style: AppTypography.body(
                        size: 13,
                        height: 1.35,
                        color: p.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Expanded(
                      child: ListView.separated(
                        itemCount: options.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final item = options[index];
                          final bool selected =
                              settings.experienceLevel == item.level;
                          return BrutalistCard(
                            inverted: selected,
                            strongBorder: selected,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            onTap: () {
                              settings.setExperienceLevel(item.level);
                              _continueToAuth(context);
                            },
                            child: Row(
                              children: [
                                SculptedChessPiece(
                                  type: item.piece,
                                  side: selected
                                      ? PieceSide.black
                                      : PieceSide.black,
                                  size: 62,
                                  rimColor: selected ? Colors.white54 : null,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              item.title,
                                              style: AppTypography.display(
                                                size: 24,
                                                color: selected
                                                    ? p.heroTextPrimary
                                                    : p.textPrimary,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          SquareLevelMeter(
                                            filledCount: item.meter,
                                            totalCount: 3,
                                            inverted: selected,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        item.desc,
                                        style: AppTypography.body(
                                          size: 11.5,
                                          height: 1.3,
                                          color: selected
                                              ? p.heroTextSecondary
                                              : p.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward,
                                  size: 18,
                                  color: selected
                                      ? p.heroTextPrimary
                                      : p.textPrimary,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const ThreeSquareMark(squareSize: 6),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Container(height: 1, color: p.border),
                        ),
                        const SizedBox(width: 16),
                        InkWell(
                          onTap: () => _continueToAuth(context),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 6,
                            ),
                            child: Text(
                              s.skip,
                              style: AppTypography.body(
                                size: 11,
                                weight: 700,
                                letterSpacing: 1.1,
                                color: p.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
