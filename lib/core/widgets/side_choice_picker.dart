import 'package:flutter/material.dart';

import '../state/app_settings.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'brutalist_widgets.dart';
import 'chess_artwork.dart';

/// White, black or a random colour for the next game.
class SideChoicePicker extends StatelessWidget {
  const SideChoicePicker({
    super.key,
    this.value,
    this.onChanged,
    this.onHero = false,
  });

  /// Drawn on the dark hero background, so the heading is light.
  final bool onHero;

  /// The choice shown; null follows the settings.
  final SideChoice? value;

  /// Called with a new choice; null saves it in the settings.
  final ValueChanged<SideChoice>? onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.strings;
    final settings = context.settings;
    final SideChoice current = value ?? settings.sideChoice;
    const BoardPiece whiteKing = BoardPiece(
      ChessPieceType.king,
      PieceSide.white,
    );
    const BoardPiece blackKing = BoardPiece(
      ChessPieceType.king,
      PieceSide.black,
    );

    Widget option(SideChoice choice, String label, List<BoardPiece> kings) {
      final bool selected = current == choice;
      return Expanded(
        child: BrutalistCard(
          key: ValueKey<String>('side-${choice.name}'),
          inverted: selected,
          strongBorder: selected,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          onTap: () => onChanged != null
              ? onChanged!(choice)
              : settings.setSideChoice(choice),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final BoardPiece k in kings)
                    ChessPieceIcon(piece: k, size: 26),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: AppTypography.body(
                  size: 12,
                  weight: 700,
                  color: selected ? p.heroTextPrimary : p.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          s.playAs,
          style: AppTypography.body(
            size: 10,
            weight: 700,
            letterSpacing: 0.9,
            color: onHero ? p.heroTextSecondary : p.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            option(SideChoice.white, s.sideWhite, const [whiteKing]),
            const SizedBox(width: 8),
            option(SideChoice.black, s.sideBlack, const [blackKing]),
            const SizedBox(width: 8),
            option(SideChoice.random, s.sideRandom, const [
              whiteKing,
              blackKing,
            ]),
          ],
        ),
      ],
    );
  }
}
