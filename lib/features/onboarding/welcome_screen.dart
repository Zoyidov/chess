import 'package:flutter/material.dart';

import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../../core/widgets/chess_artwork.dart';
import 'choose_experience_screen.dart';

/// Slide 1 — Screen 2: Welcome Intro (`WELCOME TO STRATEGIC CHESS`).
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const BrutalistTopBar(showBack: true),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.welcomeTitle,
                      style: AppTypography.display(
                        size: 46,
                        height: 0.94,
                        color: p.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      color: p.invertedFill,
                      child: Text(
                        s.playLearnCompete,
                        style: AppTypography.body(
                          size: 11,
                          weight: 600,
                          letterSpacing: 1.3,
                          color: p.invertedText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      s.welcomeSubtitle,
                      style: AppTypography.body(
                        size: 13,
                        height: 1.4,
                        color: p.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Expanded(child: WelcomeHeroArtwork(height: 250)),
                    const SizedBox(height: 14),
                    // 4-line segment indicator
                    SizedBox(
                      width: 56,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(height: 2, width: 56, color: p.textPrimary),
                          const SizedBox(height: 3),
                          Container(height: 1.5, width: 42, color: p.textMuted),
                          const SizedBox(height: 3),
                          Container(height: 1.5, width: 28, color: p.textMuted),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Split NEXT | -> CTA matching Dribbble Screen 2
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      const ChooseExperienceScreen(),
                                ),
                              );
                            },
                            child: Container(
                              height: 50,
                              alignment: Alignment.center,
                              color: p.invertedFill,
                              child: Text(
                                s.next,
                                style: AppTypography.body(
                                  size: 12,
                                  weight: 600,
                                  letterSpacing: 1.2,
                                  color: p.invertedText,
                                ),
                              ),
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const ChooseExperienceScreen(),
                              ),
                            );
                          },
                          child: Container(
                            width: 68,
                            height: 50,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: p.surface,
                              border: Border.all(
                                color: p.strongBorder,
                                width: 1,
                              ),
                            ),
                            child: Icon(
                              Icons.arrow_forward,
                              size: 20,
                              color: p.textPrimary,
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
