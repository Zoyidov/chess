import 'package:flutter/material.dart';

import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../../core/widgets/chart_widgets.dart';
import '../../core/widgets/chess_artwork.dart';

/// Slide 6 — Screen 16: Chess Academy Home (`MASTER THE GAME.`, `YOUR PROGRESS`, `CONTINUE LEARNING`).
class AcademyHomeScreen extends StatelessWidget {
  const AcademyHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final settings = context.settings;

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            BrutalistTopBar(
              showBack: true,
              leftWidget: BrandHeaderLogo(
                line1: s.academyBrand1,
                line2: s.academyBrand2,
              ),
              showDivider: false,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.masterTheGame,
                                style: AppTypography.display(
                                  size: 40,
                                  height: 0.94,
                                  color: p.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                s.academySub,
                                style: AppTypography.body(
                                  size: 11.5,
                                  color: p.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SculptedChessPiece(
                          type: ChessPieceType.knight,
                          side: PieceSide.black,
                          size: 88,
                          withPlinth: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Dark YOUR PROGRESS Card
                    BrutalistCard(
                      inverted: true,
                      padding: const EdgeInsets.all(16),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const LessonsScreen(),
                          ),
                        );
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s.yourProgress,
                                      style: AppTypography.body(
                                        size: 9.5,
                                        weight: 600,
                                        letterSpacing: 0.8,
                                        color: p.heroTextSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      s.level12,
                                      style: AppTypography.display(
                                        size: 32,
                                        color: p.heroTextPrimary,
                                      ),
                                    ),
                                    Text(
                                      s.advancedLearner,
                                      style: AppTypography.body(
                                        size: 11,
                                        color: p.heroTextSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                width: 32,
                                height: 32,
                                color: AppColors.pureWhite,
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.bar_chart,
                                  size: 18,
                                  color: AppColors.jetBlack,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  height: 5,
                                  color: Colors.white24,
                                  alignment: Alignment.centerLeft,
                                  child: const FractionallySizedBox(
                                    widthFactor: 1240 / 2000,
                                    child: ColoredBox(color: Colors.white),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                '1240 / 2000 XP',
                                style: AppTypography.body(
                                  size: 10,
                                  weight: 600,
                                  tabular: true,
                                  color: p.heroTextPrimary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    Text(
                      s.continueLearning,
                      style: AppTypography.body(
                        size: 10.5,
                        weight: 700,
                        letterSpacing: 0.9,
                        color: p.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    BrutalistCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          MiniChessBoard(
                            size: 92,
                            boardTheme: settings.boardTheme,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.italianGame,
                                  style: AppTypography.body(
                                    size: 14,
                                    weight: 700,
                                    color: p.textPrimary,
                                  ),
                                ),
                                Text(
                                  s.italianGameMeta,
                                  style: AppTypography.body(
                                    size: 10.5,
                                    color: p.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  s.italianGameDesc,
                                  style: AppTypography.body(
                                    size: 10.5,
                                    height: 1.3,
                                    color: p.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                BrutalistButton(
                                  label: s.resumeLesson,
                                  height: 36,
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            const LessonCompleteScreen(),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    Text(
                      s.dailyLesson,
                      style: AppTypography.body(
                        size: 10.5,
                        weight: 700,
                        letterSpacing: 0.9,
                        color: p.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    BrutalistCard(
                      padding: const EdgeInsets.all(12),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const LessonsScreen(),
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          MiniChessBoard(
                            size: 56,
                            boardTheme: settings.boardTheme,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.tacticalAwareness,
                                  style: AppTypography.body(
                                    size: 13.5,
                                    weight: 700,
                                    color: p.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  s.tacticalAwarenessDesc,
                                  style: AppTypography.body(
                                    size: 11,
                                    color: p.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 34,
                            height: 34,
                            color: p.invertedFill,
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.arrow_forward,
                              size: 16,
                              color: p.invertedText,
                            ),
                          ),
                        ],
                      ),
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

/// Slide 6 — Screen 17: Lessons (`01 OPENING`, `02 MIDDLE GAME`, `03 ENDGAME`).
class LessonsScreen extends StatelessWidget {
  const LessonsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;

    final List<
      ({
        String num,
        String title,
        String desc,
        int count,
        bool dark,
        ChessPieceType piece,
        PieceSide side,
      })
    >
    topics = [
      (
        num: '01',
        title: s.opening,
        desc: s.openingDesc,
        count: 18,
        dark: true,
        piece: ChessPieceType.pawn,
        side: PieceSide.white,
      ),
      (
        num: '02',
        title: s.middleGame,
        desc: s.middleGameDesc,
        count: 24,
        dark: false,
        piece: ChessPieceType.knight,
        side: PieceSide.black,
      ),
      (
        num: '03',
        title: s.endgame,
        desc: s.endgameDesc,
        count: 16,
        dark: false,
        piece: ChessPieceType.king,
        side: PieceSide.black,
      ),
    ];

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            BrutalistTopBar(title: s.lessonsTitle, showBack: true),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      s.lessonsSub,
                      style: AppTypography.body(
                        size: 12.5,
                        color: p.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ...topics.map(
                      (t) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: BrutalistCard(
                          inverted: t.dark,
                          padding: const EdgeInsets.all(14),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const LessonCompleteScreen(),
                              ),
                            );
                          },
                          child: Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      t.num,
                                      style: AppTypography.body(
                                        size: 10,
                                        weight: 600,
                                        color: t.dark
                                            ? p.heroTextSecondary
                                            : p.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      t.title,
                                      style: AppTypography.display(
                                        size: 30,
                                        color: t.dark
                                            ? p.heroTextPrimary
                                            : p.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      t.desc,
                                      style: AppTypography.body(
                                        size: 11,
                                        height: 1.3,
                                        color: t.dark
                                            ? p.heroTextSecondary
                                            : p.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      s.lessonsCount(t.count),
                                      style: AppTypography.body(
                                        size: 11,
                                        weight: 600,
                                        color: t.dark
                                            ? p.heroTextPrimary
                                            : p.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Icon(
                                    Icons.arrow_forward,
                                    size: 18,
                                    color: t.dark
                                        ? p.heroTextPrimary
                                        : p.textPrimary,
                                  ),
                                  const SizedBox(height: 6),
                                  SculptedChessPiece(
                                    type: t.piece,
                                    side: t.side,
                                    size: 74,
                                    withPlinth: t.dark,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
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

/// Slide 6 — Screen 18: Lesson Complete (`LESSON COMPLETE!`, `+120 XP`, `92%`, `08:45`).
class LessonCompleteScreen extends StatelessWidget {
  const LessonCompleteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final settings = context.settings;

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            BrutalistTopBar(
              showBack: false,
              showDivider: false,
              leftWidget: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: Icon(Icons.close, color: p.textPrimary),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.lessonComplete,
                                style: AppTypography.display(
                                  size: 40,
                                  height: 0.94,
                                  color: p.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                s.lessonCompleteSub,
                                style: AppTypography.body(
                                  size: 12,
                                  color: p.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SculptedChessPiece(
                          type: ChessPieceType.king,
                          side: PieceSide.white,
                          size: 98,
                          withPlinth: true,
                          withConfetti: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Dark 3-column summary card
                    BrutalistCard(
                      inverted: true,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 14,
                      ),
                      child: IntrinsicHeight(
                        child: Row(
                          children: [
                            Expanded(
                              child: _LessonMetricCol(
                                label: s.xpEarned,
                                value: '+120',
                                sub: s.xpPoints,
                              ),
                            ),
                            VerticalDivider(color: Colors.white24, width: 16),
                            Expanded(
                              child: _LessonMetricCol(
                                label: s.accuracy.toUpperCase(),
                                value: '92%',
                                sub: s.greatPerformance,
                              ),
                            ),
                            VerticalDivider(color: Colors.white24, width: 16),
                            Expanded(
                              child: _LessonMetricCol(
                                label: s.timeTaken,
                                value: '08:45',
                                sub: s.minutes,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // LEVEL 12 / TOTAL XP Card
                    BrutalistCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.level12.split(' ').first,
                                style: AppTypography.body(
                                  size: 9.5,
                                  color: p.textSecondary,
                                ),
                              ),
                              Text(
                                '12',
                                style: AppTypography.display(
                                  size: 30,
                                  color: p.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.totalXp,
                                  style: AppTypography.body(
                                    size: 9.5,
                                    color: p.textSecondary,
                                  ),
                                ),
                                Text(
                                  '1240 / 2000',
                                  style: AppTypography.body(
                                    size: 13,
                                    weight: 700,
                                    tabular: true,
                                    color: p.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  height: 4,
                                  color: p.border,
                                  alignment: Alignment.centerLeft,
                                  child: FractionallySizedBox(
                                    widthFactor: 0.62,
                                    child: Container(color: p.invertedFill),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 72,
                            child: SparklineChart(
                              values: const [10, 14, 13, 18, 22, 27],
                              lineColor: p.textPrimary,
                              height: 32,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // NEXT LESSON Card
                    BrutalistCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.nextLesson,
                                  style: AppTypography.body(
                                    size: 9.5,
                                    weight: 700,
                                    color: p.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  s.defendingEndgame,
                                  style: AppTypography.body(
                                    size: 13.5,
                                    weight: 700,
                                    color: p.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  s.defendingEndgameDesc,
                                  style: AppTypography.body(
                                    size: 11,
                                    color: p.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          MiniChessBoard(
                            size: 62,
                            boardTheme: settings.boardTheme,
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 30,
                            height: 30,
                            color: p.invertedFill,
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.arrow_forward,
                              size: 15,
                              color: p.invertedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    BrutalistButton(
                      label: s.continueLearning,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(height: 10),
                    BrutalistButton(
                      label: s.backToLessons,
                      outlined: true,
                      showArrow: false,
                      onPressed: () => Navigator.of(context).pop(),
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

class _LessonMetricCol extends StatelessWidget {
  const _LessonMetricCol({
    required this.label,
    required this.value,
    required this.sub,
  });

  final String label;
  final String value;
  final String sub;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          style: AppTypography.body(
            size: 8.5,
            weight: 600,
            color: p.heroTextSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTypography.display(size: 32, color: p.heroTextPrimary),
        ),
        Text(
          sub,
          textAlign: TextAlign.center,
          style: AppTypography.body(size: 9, color: p.heroTextSecondary),
        ),
      ],
    );
  }
}
