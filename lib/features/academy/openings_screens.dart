import 'package:flutter/material.dart';

import '../../core/chess/chess_game.dart';
import '../../core/chess/openings.dart';
import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../../core/widgets/chess_artwork.dart';
import 'lesson_screens.dart';

/// The list of popular openings.
class OpeningsScreen extends StatelessWidget {
  const OpeningsScreen({super.key});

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
            BrutalistTopBar(title: s.openingsTitle, showBack: true),
            Expanded(
              child: ListView.separated(
                key: const ValueKey('openings-list'),
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
                itemCount: kOpenings.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final ChessOpening o = kOpenings[i];
                  final bool done = settings.isLessonDone(o.toLesson().id);
                  return BrutalistCard(
                    key: ValueKey<String>('opening-${o.id}'),
                    padding: const EdgeInsets.all(12),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => OpeningViewerScreen(opening: o),
                      ),
                    ),
                    child: Row(
                      children: [
                        MiniChessBoard(
                          size: 64,
                          boardTheme: settings.boardTheme,
                          board: ChessPosition.fromFen(o.fenAt(o.moves.length))
                              .board,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.tr(o.name),
                                style: AppTypography.body(
                                  size: 14,
                                  weight: 700,
                                  color: p.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                context.tr(o.summary),
                                style: AppTypography.body(
                                  size: 11.5,
                                  height: 1.3,
                                  color: p.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                o.side == PieceSide.white
                                    ? s.forWhite
                                    : s.forBlack,
                                style: AppTypography.body(
                                  size: 10.5,
                                  weight: 700,
                                  color: p.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          done ? Icons.check_circle : Icons.arrow_forward,
                          size: 18,
                          color: done ? p.positive : p.textPrimary,
                        ),
                      ],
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

/// Steps through one opening on the board, a comment for every move.
class OpeningViewerScreen extends StatefulWidget {
  const OpeningViewerScreen({super.key, required this.opening});

  final ChessOpening opening;

  @override
  State<OpeningViewerScreen> createState() => _OpeningViewerScreenState();
}

class _OpeningViewerScreenState extends State<OpeningViewerScreen> {
  late final ChessGame _game = ChessGame.fromMoves(widget.opening.moves);
  int _ply = 0;

  ChessOpening get o => widget.opening;

  void _go(int ply) =>
      setState(() => _ply = ply.clamp(0, o.moves.length).toInt());

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final AppSettingsController settings = context.settings;
    final List<PlayedMove> moves = _game.moves;
    final PlayedMove? last = _ply == 0 ? null : moves[_ply - 1];
    final ChessPosition pos = last?.after ?? ChessPosition.fromFen(kStartFen);

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Column(
          children: [
            BrutalistTopBar(title: context.tr(o.name), showBack: true),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ChessBoardWidget(
                      key: const ValueKey('opening-board'),
                      board: pos.board,
                      boardTheme: settings.boardTheme,
                      lastMoveFrom: last?.move.from,
                      lastMoveTo: last?.move.to,
                      flipped: o.side == PieceSide.black,
                      enableDrag: false,
                    ),
                    const SizedBox(height: 12),
                    _MoveStrip(
                      moves: moves,
                      current: _ply,
                      onTap: (i) => _go(i + 1),
                    ),
                    const SizedBox(height: 12),
                    BrutalistCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _ply == 0
                                ? context.tr(o.summary)
                                : '${s.openingMoveOf(_ply, o.moves.length)} · ${_moveLabel(_ply - 1, moves)}',
                            style: AppTypography.body(
                              size: 10.5,
                              weight: 700,
                              color: p.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _ply == 0
                                ? s.startPosition
                                : context.tr(o.notes[_ply - 1]),
                            key: const ValueKey('opening-note'),
                            style: AppTypography.body(
                              size: 13.5,
                              height: 1.4,
                              color: p.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: BrutalistButton(
                            key: const ValueKey('opening-prev'),
                            label: s.previous,
                            outlined: true,
                            showArrow: false,
                            height: 44,
                            onPressed: _ply == 0 ? null : () => _go(_ply - 1),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: BrutalistButton(
                            key: const ValueKey('opening-next'),
                            label: s.nextMove,
                            height: 44,
                            onPressed: _ply == o.moves.length
                                ? null
                                : () => _go(_ply + 1),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    BrutalistButton(
                      key: const ValueKey('opening-practice'),
                      label: s.practiceOpening,
                      outlined: true,
                      height: 44,
                      trailingIcon: Icons.school_outlined,
                      onPressed: () => openLesson(context, o.toLesson()),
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

  static String _moveLabel(int index, List<PlayedMove> moves) {
    final int number = index ~/ 2 + 1;
    return index.isEven
        ? '$number. ${moves[index].san}'
        : '$number... ${moves[index].san}';
  }
}

class _MoveStrip extends StatelessWidget {
  const _MoveStrip({
    required this.moves,
    required this.current,
    required this.onTap,
  });

  final List<PlayedMove> moves;
  final int current;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (int i = 0; i < moves.length; i++)
          GestureDetector(
            key: ValueKey<String>('opening-move-$i'),
            onTap: () => onTap(i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: i == current - 1 ? p.textPrimary : p.surface,
                border: Border.all(color: p.strongBorder, width: 1),
              ),
              child: Text(
                i.isEven ? '${i ~/ 2 + 1}. ${moves[i].san}' : moves[i].san,
                style: AppTypography.body(
                  size: 11.5,
                  weight: 600,
                  color: i == current - 1 ? p.background : p.textPrimary,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
