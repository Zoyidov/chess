import 'package:flutter/material.dart';

import '../state/app_settings.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'brutalist_dialogs.dart';
import 'brutalist_widgets.dart';
import 'chess_artwork.dart';

/// Board colours, piece style and piece size, in one sheet that can be
/// opened during a game. Each change shows on the board at once.
Future<void> showAppearanceSheet(BuildContext context) =>
    showBrutalistSheet<void>(
      context: context,
      builder: (ctx) => BrutalistSheet(
        title: ctx.strings.boardLook,
        child: const SingleChildScrollView(
          key: ValueKey('appearance-sheet'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              BoardThemePicker(),
              SizedBox(height: 8),
              PieceSetPicker(),
              SizedBox(height: 8),
              PieceSizePicker(),
            ],
          ),
        ),
      ),
    );

/// Board colours: one row, and the rest behind "View more".
class BoardThemePicker extends StatefulWidget {
  const BoardThemePicker({super.key});

  @override
  State<BoardThemePicker> createState() => BoardThemePickerState();
}

class BoardThemePickerState extends State<BoardThemePicker> {
  static const int _perRow = 4;
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final settings = context.settings;
    final List<({BoardThemeType type, String label})> all = [
      (type: BoardThemeType.classic, label: s.classicTheme),
      (type: BoardThemeType.wood, label: s.woodTheme),
      (type: BoardThemeType.blue, label: s.blueTheme),
      (type: BoardThemeType.green, label: s.greenTheme),
      (type: BoardThemeType.marble, label: s.marbleTheme),
      (type: BoardThemeType.walnut, label: s.walnutTheme),
      (type: BoardThemeType.ocean, label: s.oceanTheme),
      (type: BoardThemeType.coral, label: s.coralTheme),
      (type: BoardThemeType.purple, label: s.purpleTheme),
      (type: BoardThemeType.night, label: s.nightTheme),
    ];
    List<({BoardThemeType type, String label})> shown = all;
    if (!_open && all.length > _perRow) {
      shown = all.take(_perRow).toList();
      // The chosen board stays in sight even when it is further down.
      final int at = all.indexWhere((t) => t.type == settings.boardTheme);
      if (at >= _perRow) shown[_perRow - 1] = all[at];
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              s.boardTheme,
              style: AppTypography.body(
                size: 10,
                weight: 700,
                letterSpacing: 0.9,
                color: p.textSecondary,
              ),
            ),
            if (all.length > _perRow)
              InkWell(
                key: const ValueKey('board-themes-more'),
                onTap: () => setState(() => _open = !_open),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _open ? s.viewLess : s.viewMore,
                        style: AppTypography.body(
                          size: 10.5,
                          weight: 600,
                          color: p.textPrimary,
                        ),
                      ),
                      Icon(
                        _open ? Icons.expand_less : Icons.expand_more,
                        size: 16,
                        color: p.textPrimary,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child: Column(
            children: [
              for (int row = 0; row < shown.length; row += _perRow)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: List.generate(_perRow, (i) {
                      if (row + i >= shown.length) {
                        return const Expanded(child: SizedBox());
                      }
                      final t = shown[row + i];
                      final bool selected = settings.boardTheme == t.type;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: i == _perRow - 1 ? 0 : 8,
                          ),
                          child: BrutalistCard(
                            key: ValueKey<String>('board-theme-${t.type.name}'),
                            strongBorder: selected,
                            padding: const EdgeInsets.all(6),
                            onTap: () => settings.setBoardTheme(t.type),
                            child: Column(
                              children: [
                                Text(
                                  t.label,
                                  style: AppTypography.body(
                                    size: 9.5,
                                    weight: selected ? 700 : 500,
                                    color: p.textPrimary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                MiniChessBoard(
                                  size: 56,
                                  boardTheme: t.type,
                                  showPieces: true,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Chooses how the pieces look: one row, the rest behind "View more".
class PieceSetPicker extends StatefulWidget {
  const PieceSetPicker({super.key});

  @override
  State<PieceSetPicker> createState() => PieceSetPickerState();
}

class PieceSetPickerState extends State<PieceSetPicker> {
  static const int _perRow = 4;
  bool _open = false;

  String _label(BuildContext context, PieceSetType set) => switch (set) {
    PieceSetType.standard => context.strings.standardPieces,
    PieceSetType.classic => context.strings.classicTheme,
    PieceSetType.chessnut => 'Chessnut',
    PieceSetType.fantasy => 'Fantasy',
    PieceSetType.spatial => 'Spatial',
    PieceSetType.celtic => 'Celtic',
    PieceSetType.pixel => context.strings.pixelPieces,
  };

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final settings = context.settings;
    const List<PieceSetType> all = PieceSetType.values;
    List<PieceSetType> shown = all;
    if (!_open && all.length > _perRow) {
      shown = all.take(_perRow).toList();
      // The chosen set stays in sight even when it is further down.
      final int at = all.indexOf(settings.pieceSet);
      if (at >= _perRow) shown[_perRow - 1] = all[at];
    }
    final (Color light, Color dark) = settings.boardTheme.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              s.pieceSet,
              style: AppTypography.body(
                size: 10,
                weight: 700,
                letterSpacing: 0.9,
                color: p.textSecondary,
              ),
            ),
            InkWell(
              key: const ValueKey('piece-sets-more'),
              onTap: () => setState(() => _open = !_open),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _open ? s.viewLess : s.viewMore,
                      style: AppTypography.body(
                        size: 10.5,
                        weight: 600,
                        color: p.textPrimary,
                      ),
                    ),
                    Icon(
                      _open ? Icons.expand_less : Icons.expand_more,
                      size: 16,
                      color: p.textPrimary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child: Column(
            children: [
              for (int row = 0; row < shown.length; row += _perRow)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: List.generate(_perRow, (i) {
                      if (row + i >= shown.length) {
                        return const Expanded(child: SizedBox());
                      }
                      final PieceSetType set = shown[row + i];
                      final bool selected = settings.pieceSet == set;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: i == _perRow - 1 ? 0 : 8,
                          ),
                          child: BrutalistCard(
                            key: ValueKey<String>('piece-set-${set.name}'),
                            strongBorder: selected,
                            padding: const EdgeInsets.all(6),
                            onTap: () => settings.setPieceSet(set),
                            child: Column(
                              children: [
                                Text(
                                  _label(context, set),
                                  style: AppTypography.body(
                                    size: 9.5,
                                    weight: selected ? 700 : 500,
                                    color: p.textPrimary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                // A preview in this set's own pictures, on
                                // the chosen board's colours.
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    ColoredBox(
                                      color: light,
                                      child: ChessPieceIcon(
                                        piece: const BoardPiece(
                                          ChessPieceType.knight,
                                          PieceSide.white,
                                        ),
                                        size: 28,
                                        pieceSet: set,
                                      ),
                                    ),
                                    ColoredBox(
                                      color: dark,
                                      child: ChessPieceIcon(
                                        piece: const BoardPiece(
                                          ChessPieceType.king,
                                          PieceSide.black,
                                        ),
                                        size: 28,
                                        pieceSet: set,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// How large the pieces stand in their squares.
class PieceSizePicker extends StatelessWidget {
  const PieceSizePicker({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final settings = context.settings;
    final double scale = settings.pieceScale;
    final (Color light, Color dark) = settings.boardTheme.colors;
    const double square = 40;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                s.pieceSize,
                style: AppTypography.body(
                  size: 10,
                  weight: 700,
                  letterSpacing: 0.9,
                  color: p.textSecondary,
                ),
              ),
            ),
            Text(
              '${(scale * 100).round()}%',
              key: const ValueKey('piece-size-value'),
              style: AppTypography.body(
                size: 11,
                weight: 700,
                color: p.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            // A preview of one square at the chosen size.
            for (final (Color c, BoardPiece piece) in <(Color, BoardPiece)>[
              (light, const BoardPiece(ChessPieceType.queen, PieceSide.white)),
              (dark, const BoardPiece(ChessPieceType.knight, PieceSide.black)),
            ])
              ColoredBox(
                color: c,
                child: SizedBox.square(
                  dimension: square,
                  child: ClipRect(
                    child: Transform.scale(
                      scale: scale,
                      child: ChessPieceIcon(piece: piece, size: square),
                    ),
                  ),
                ),
              ),
            Expanded(
              child: Slider(
                key: const ValueKey('piece-size-slider'),
                value: scale,
                min: AppSettingsController.minPieceScale,
                max: AppSettingsController.maxPieceScale,
                divisions: 8,
                activeColor: p.textPrimary,
                inactiveColor: p.border,
                label: '${(scale * 100).round()}%',
                onChanged: settings.setPieceScale,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
