import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/localization/online_strings.dart';
import '../../core/online/online_models.dart';
import '../../core/online/online_service.dart';
import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../../core/widgets/chess_artwork.dart';
import '../online/friends_screen.dart';
import '../online/online_lobby_screen.dart';
import '../online/online_match_screen.dart';
import 'live_match_screens.dart';

/// Slide 4 — Screen 10: Choose Game Mode (`ONLINE MATCH`, `PLAY WITH FRIEND`, `AI MATCH`, `LOCAL PASS & PLAY`).
class ChooseGameModeScreen extends StatelessWidget {
  const ChooseGameModeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final settings = context.settings;

    final List<
      ({
        GameModeType mode,
        IconData icon,
        String title,
        String desc,
        VoidCallback onTap,
      })
    >
    modes = [
      (
        mode: GameModeType.online,
        icon: Icons.language,
        title: s.onlineMatch,
        desc: s.onlineMatchDesc,
        onTap: () {
          settings.setGameMode(GameModeType.online);
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const OnlineLobbyScreen()),
          );
        },
      ),
      (
        mode: GameModeType.friend,
        icon: Icons.people_outline,
        title: s.playWithFriend,
        desc: s.playWithFriendDesc,
        onTap: () {
          settings.setGameMode(GameModeType.friend);
          final OnlineService online = OnlineScope.read(context);
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => online.isSignedIn
                  ? const FriendsScreen()
                  : const LiveMatchScreen(mode: GameModeType.friend),
            ),
          );
        },
      ),
      (
        mode: GameModeType.ai,
        icon: Icons.smart_toy_outlined,
        title: s.aiMatch,
        desc: s.aiMatchDesc,
        onTap: () {
          settings.setGameMode(GameModeType.ai);
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const AiDifficultyScreen()),
          );
        },
      ),
      (
        mode: GameModeType.localPassPlay,
        icon: Icons.grid_on,
        title: s.localPassPlay,
        desc: s.localPassPlayDesc,
        onTap: () {
          settings.setGameMode(GameModeType.localPassPlay);
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const LiveMatchScreen()),
          );
        },
      ),
    ];

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            const BrutalistTopBar(showBack: true, showDivider: false),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 2, 18, 20),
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
                                s.chooseGameModeTitle,
                                style: AppTypography.display(
                                  size: 42,
                                  height: 0.94,
                                  color: p.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                s.chooseGameModeSub,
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
                          side: PieceSide.black,
                          size: 86,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ...modes.map((m) {
                      final bool selected = settings.gameMode == m.mode;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: BrutalistCard(
                          inverted: selected,
                          strongBorder: selected,
                          padding: const EdgeInsets.all(14),
                          onTap: m.onTap,
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                color: selected
                                    ? AppColors.pureWhite
                                    : p.invertedFill,
                                alignment: Alignment.center,
                                child: Icon(
                                  m.icon,
                                  size: 24,
                                  color: selected
                                      ? AppColors.jetBlack
                                      : p.invertedText,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      m.title,
                                      style: AppTypography.display(
                                        size: 22,
                                        color: selected
                                            ? p.heroTextPrimary
                                            : p.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      m.desc,
                                      style: AppTypography.body(
                                        size: 11,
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
                        ),
                      );
                    }),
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

/// Slide 4 — Screen 11: AI Difficulty (`BEGINNER` through `GRANDMASTER`).
class AiDifficultyScreen extends StatelessWidget {
  const AiDifficultyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final settings = context.settings;

    final List<
      ({
        AiDifficultyLevel level,
        String title,
        String desc,
        int bars,
        bool crown,
      })
    >
    tiers = [
      (
        level: AiDifficultyLevel.beginner,
        title: s.beginner,
        desc: s.beginnerDesc.replaceAll('\n', ' '),
        bars: 1,
        crown: false,
      ),
      (
        level: AiDifficultyLevel.easy,
        title: s.easy,
        desc: s.easyDesc,
        bars: 2,
        crown: false,
      ),
      (
        level: AiDifficultyLevel.medium,
        title: s.medium,
        desc: s.mediumDesc,
        bars: 3,
        crown: false,
      ),
      (
        level: AiDifficultyLevel.hard,
        title: s.hard,
        desc: s.hardDesc,
        bars: 4,
        crown: false,
      ),
      (
        level: AiDifficultyLevel.expert,
        title: s.expert,
        desc: s.expertDesc,
        bars: 5,
        crown: false,
      ),
      (
        level: AiDifficultyLevel.grandmaster,
        title: s.grandmaster,
        desc: s.grandmasterDesc,
        bars: 5,
        crown: true,
      ),
    ];

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            const BrutalistTopBar(showBack: true, showDivider: false),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 2, 18, 16),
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
                                s.aiDifficultyTitle,
                                style: AppTypography.display(
                                  size: 40,
                                  height: 0.94,
                                  color: p.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                s.aiDifficultySub,
                                style: AppTypography.body(
                                  size: 11.5,
                                  color: p.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SculptedChessPiece(
                          type: ChessPieceType.pawn,
                          side: PieceSide.white,
                          size: 86,
                          withPlinth: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListView.separated(
                        itemCount: tiers.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, idx) {
                          final item = tiers[idx];
                          final bool selected =
                              settings.aiDifficulty == item.level;
                          return BrutalistCard(
                            inverted: selected,
                            strongBorder: selected,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 11,
                            ),
                            onTap: () => settings.setAiDifficulty(item.level),
                            child: Row(
                              children: [
                                Icon(
                                  item.crown
                                      ? Icons.workspace_premium_outlined
                                      : Icons.bar_chart,
                                  size: 20,
                                  color: selected
                                      ? p.heroTextPrimary
                                      : p.textSecondary,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        style: AppTypography.display(
                                          size: 20,
                                          color: selected
                                              ? p.heroTextPrimary
                                              : p.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        item.desc,
                                        style: AppTypography.body(
                                          size: 10.5,
                                          color: selected
                                              ? p.heroTextSecondary
                                              : p.textSecondary,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                SquareLevelMeter(
                                  filledCount: item.bars,
                                  totalCount: 5,
                                  inverted: selected,
                                  size: 6.5,
                                ),
                                const SizedBox(width: 12),
                                Container(
                                  width: 16,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: selected
                                          ? p.heroTextPrimary
                                          : p.textMuted,
                                      width: 1.5,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: selected
                                      ? Container(
                                          width: 6,
                                          height: 6,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: p.heroTextPrimary,
                                          ),
                                        )
                                      : null,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    BrutalistButton(
                      label: s.confirmSelection,
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const LiveMatchScreen(),
                          ),
                        );
                      },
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

/// Slide 4 — Screen 12: Matchmaking Orbital Radar (`SEARCHING FOR OPPONENT`).
class MatchmakingScreen extends StatefulWidget {
  const MatchmakingScreen({super.key, this.timeControl});

  /// Searches the real queue for this clock. Without it (no server) the
  /// screen is a preview that starts a game against the AI.
  final TimeControl? timeControl;

  @override
  State<MatchmakingScreen> createState() => _MatchmakingScreenState();
}

class _MatchmakingScreenState extends State<MatchmakingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _radarCtrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();

  final ValueNotifier<int> _seconds = ValueNotifier<int>(0);
  Timer? _clockTimer;
  OnlineService? _service;
  bool _searching = false;

  bool get _real => widget.timeControl != null;

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _seconds.value++;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_real && _service == null) {
      _service = OnlineScope.read(context);
      _search();
    }
  }

  Future<void> _search() async {
    final OnlineService svc = _service!;
    _searching = true;
    try {
      final String? id = await svc.findMatch(widget.timeControl!);
      if (!mounted || id == null) return;
      _searching = false;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => OnlineMatchScreen(gameId: id),
        ),
      );
    } on OnlineException catch (e) {
      if (!mounted) return;
      _searching = false;
      final String msg = context.strings.online.error(e.code);
      Navigator.of(context).pop();
      ScaffoldMessenger.maybeOf(
        context,
      )?.showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  void _cancel() {
    if (_real) _service?.cancelMatchmaking();
    _searching = false;
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    if (_searching) _service?.cancelMatchmaking();
    _radarCtrl.dispose();
    _clockTimer?.cancel();
    _seconds.dispose();
    super.dispose();
  }

  String _formatClock(int totalSec) {
    final int m = totalSec ~/ 60;
    final int s = totalSec % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final int? myRating = _real ? context.online.profile?.rating : null;

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            const BrutalistTopBar(showBack: true, showDivider: false),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      s.matchmakingTitle,
                      textAlign: TextAlign.center,
                      style: AppTypography.display(
                        size: 40,
                        color: p.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      s.searchingOpponent,
                      textAlign: TextAlign.center,
                      style: AppTypography.display(
                        size: 20,
                        color: p.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s.searchingDesc,
                      textAlign: TextAlign.center,
                      style: AppTypography.body(
                        size: 11.5,
                        color: p.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Orbital Radar with central black pawn and 4 orbiting white pawns
                    Expanded(
                      child: GestureDetector(
                        onTap: _real
                            ? null
                            : () {
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const LiveMatchScreen(),
                                  ),
                                );
                              },
                        child: AnimatedBuilder(
                          animation: _radarCtrl,
                          builder: (context, _) {
                            final double angle = _radarCtrl.value * math.pi * 2;
                            return LayoutBuilder(
                              builder: (context, constraints) {
                                final double box = math.min(
                                  constraints.maxWidth,
                                  constraints.maxHeight,
                                );
                                final double orbitR = box * 0.36;
                                return Center(
                                  child: SizedBox(
                                    width: box,
                                    height: box,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        CustomPaint(
                                          size: Size.square(box),
                                          painter: _RadarRingsPainter(
                                            ringColor: p.border,
                                            accentColor: p.textPrimary,
                                            angle: angle,
                                          ),
                                        ),
                                        const SculptedChessPiece(
                                          type: ChessPieceType.pawn,
                                          side: PieceSide.black,
                                          size: 80,
                                        ),
                                        for (int i = 0; i < 4; i++)
                                          Transform.translate(
                                            offset: Offset(
                                              math.cos(
                                                    angle + i * math.pi / 2,
                                                  ) *
                                                  orbitR,
                                              math.sin(
                                                    angle + i * math.pi / 2,
                                                  ) *
                                                  orbitR,
                                            ),
                                            child: Opacity(
                                              opacity: 0.72,
                                              child: Transform.rotate(
                                                angle: (i - 1.5) * 0.28,
                                                child: const SculptedChessPiece(
                                                  type: ChessPieceType.pawn,
                                                  side: PieceSide.white,
                                                  size: 32,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    ValueListenableBuilder<int>(
                      valueListenable: _seconds,
                      builder: (context, sec, _) => Text(
                        _formatClock(sec),
                        textAlign: TextAlign.center,
                        style: AppTypography.display(
                          size: 32,
                          color: p.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      s.estimatedWait,
                      textAlign: TextAlign.center,
                      style: AppTypography.body(
                        size: 11,
                        color: p.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 2-column rating + search range box
                    BrutalistCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: IntrinsicHeight(
                        child: Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          s.yourRating.toUpperCase(),
                                          style: AppTypography.body(
                                            size: 9,
                                            weight: 600,
                                            color: p.textSecondary,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          '${myRating ?? 1426}',
                                          style: AppTypography.display(
                                            size: 28,
                                            color: p.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          s.knightRank,
                                          style: AppTypography.body(
                                            size: 9,
                                            weight: 600,
                                            color: p.textSecondary,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const SculptedChessPiece(
                                    type: ChessPieceType.knight,
                                    side: PieceSide.black,
                                    size: 34,
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              width: 1,
                              margin: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              color: p.border,
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    s.searchRange,
                                    style: AppTypography.body(
                                      size: 9,
                                      weight: 600,
                                      color: p.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    myRating == null
                                        ? '1400 - 1600'
                                        : '${myRating - 200} - ${myRating + 200}',
                                    style: AppTypography.display(
                                      size: 24,
                                      color: p.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    widget.timeControl?.key ?? '±100',
                                    style: AppTypography.body(
                                      size: 10.5,
                                      color: p.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: BrutalistButton(
                            label: s.cancelSearch,
                            outlined: true,
                            showArrow: false,
                            onPressed: _cancel,
                          ),
                        ),
                        if (!_real) ...[
                          const SizedBox(width: 10),
                          Expanded(
                            child: BrutalistButton(
                              label: s.liveMatch,
                              onPressed: () {
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const LiveMatchScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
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

class _RadarRingsPainter extends CustomPainter {
  const _RadarRingsPainter({
    required this.ringColor,
    required this.accentColor,
    required this.angle,
  });

  final Color ringColor;
  final Color accentColor;
  final double angle;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double maxR = size.width * 0.45;
    final Paint ringPaint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (final double factor in [0.42, 0.68, 0.94]) {
      canvas.drawCircle(c, maxR * factor, ringPaint);
    }

    // Subtle radar orbital dots
    final Paint dotPaint = Paint()..color = accentColor;
    for (int i = 0; i < 4; i++) {
      final double a = angle + i * math.pi / 2 + 0.5;
      final double r = maxR * 0.68;
      canvas.drawCircle(
        Offset(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r),
        2.5,
        dotPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RadarRingsPainter oldDelegate) =>
      oldDelegate.angle != angle || oldDelegate.ringColor != ringColor;
}
