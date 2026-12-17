import 'package:flutter/material.dart';

import '../../core/chess/chess_game.dart';
import '../../core/localization/app_strings.dart';
import '../../core/state/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_widgets.dart';
import '../../core/widgets/chess_artwork.dart';

/// How long the board stays after the game ends, so the last move, the
/// falling king and the stamp are seen before the result screen opens.
Duration resultDelay(GameResult r) =>
    Duration(milliseconds: r.reason == GameEndReason.checkmate ? 3200 : 2200);

/// Closes a dialog, sheet or screen opened over the game, so the result
/// replaces the game and not what lies on top of it.
void closeRoutesAbove(BuildContext context) {
  final ModalRoute<Object?>? own = ModalRoute.of(context);
  if (own == null || own.isCurrent) return;
  Navigator.of(context).popUntil((route) => route == own);
}

/// Square of the king that lost, or null for a draw or a running game.
int? fallenKingSquare(ChessGame game, GameResult? result) {
  final PieceSide? winner = result?.winner;
  return winner == null ? null : game.position.kingSquare(winner.opposite);
}

/// The board with a stamp dropped on it when the game is over.
class BoardStage extends StatelessWidget {
  const BoardStage({super.key, required this.board, this.stamp});

  final Widget board;
  final String? stamp;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final String? text = stamp;
    return Stack(
      alignment: Alignment.center,
      children: [
        board,
        if (text != null)
          IgnorePointer(
            child: TweenAnimationBuilder<double>(
              key: ValueKey('stamp-$text'),
              tween: Tween<double>(begin: 0, end: 1),
              duration: const Duration(milliseconds: 1500),
              builder: (context, v, child) {
                // Waits for the king to fall first.
                final double t = ((v - 0.68) / 0.32).clamp(0.0, 1.0);
                return Opacity(
                  opacity: (t * 3).clamp(0.0, 1.0),
                  child: Transform.rotate(
                    angle: -0.09,
                    child: Transform.scale(
                      scale: 2.4 - 1.4 * Curves.easeOutBack.transform(t),
                      child: child,
                    ),
                  ),
                );
              },
              child: Container(
                key: const ValueKey('end-stamp'),
                margin: const EdgeInsets.symmetric(horizontal: 30),
                padding: const EdgeInsets.fromLTRB(22, 13, 22, 10),
                decoration: BoxDecoration(
                  color: AppColors.jetBlack,
                  border: Border.all(color: AppColors.pureWhite, width: 3),
                  boxShadow: <BoxShadow>[
                    BoxShadow(color: p.negative, offset: const Offset(6, 6)),
                  ],
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    text.toUpperCase(),
                    style: AppTypography.display(
                      size: 42,
                      letterSpacing: 2,
                      color: AppColors.pureWhite,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Pieces taken and lost so far, with the lead in pawns.
class CapturedPiecesCard extends StatelessWidget {
  const CapturedPiecesCard({super.key, required this.game, this.mySide});

  final ChessGame game;

  /// The player on this device, or null when two people share it.
  final PieceSide? mySide;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final AppStrings s = context.strings;
    final PieceSide first = mySide ?? PieceSide.white;
    final int balance = game.materialBalance;

    Widget row(PieceSide taker, String label) {
      final int lead = taker == PieceSide.white ? balance : -balance;
      final Map<ChessPieceType, int> seen = <ChessPieceType, int>{};
      return SizedBox(
        height: 30,
        child: Row(
          children: [
            SizedBox(
              width: 72,
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body(
                  size: 11,
                  weight: 700,
                  color: p.textSecondary,
                ),
              ),
            ),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Container(
                  // Black pieces need a light ground in dark mode.
                  color: p.isDark && game.capturedBy(taker).isNotEmpty
                      ? const Color(0xFFBDBDBD)
                      : null,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    children: [
                      for (final BoardPiece piece in game.capturedBy(taker))
                        _TakenPiece(
                          key: ValueKey(
                            '${piece.type.name}-'
                            '${seen[piece.type] = (seen[piece.type] ?? 0) + 1}',
                          ),
                          piece: piece,
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (lead > 0)
              Container(
                margin: const EdgeInsets.only(left: 8),
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                color: p.invertedFill,
                child: Text(
                  '+$lead',
                  style: AppTypography.body(
                    size: 12,
                    weight: 700,
                    tabular: true,
                    color: p.invertedText,
                  ),
                ),
              ),
          ],
        ),
      );
    }

    return BrutalistCard(
      key: const ValueKey('captured-card'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Column(
        children: [
          row(first, mySide == null ? s.whiteSide : s.piecesTaken),
          Divider(height: 1, color: p.border),
          row(first.opposite, mySide == null ? s.blackSide : s.piecesLost),
        ],
      ),
    );
  }
}

class _TakenPiece extends StatelessWidget {
  const _TakenPiece({super.key, required this.piece});

  final BoardPiece piece;

  @override
  Widget build(BuildContext context) => Align(
    widthFactor: 0.72,
    child: TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutBack,
      builder: (context, t, child) => Transform.scale(scale: t, child: child),
      child: ChessPieceIcon(piece: piece, size: 28),
    ),
  );
}
