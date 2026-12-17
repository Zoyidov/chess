/// Moves set in advance, while the opponent is still thinking.
library;

import 'chess_engine.dart';

/// A move the player wants to make as soon as it is their turn.
class Premove {
  const Premove(this.from, this.to);

  final int from;
  final int to;

  Set<int> get squares => <int>{from, to};

  /// The legal move this becomes in [position], or null when the opponent's
  /// move made it impossible. A pawn reaching the last rank takes a queen.
  ChessMove? resolve(ChessPosition position) {
    ChessMove? found;
    for (final ChessMove m in position.legalMovesFrom(from)) {
      if (m.to != to) continue;
      if (m.promotion == null || m.promotion == ChessPieceType.queen) {
        found = m;
      }
    }
    return found;
  }

  @override
  bool operator ==(Object other) =>
      other is Premove && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(from, to);
}

/// Squares the piece on [from] could ever reach. Pieces in the way don't
/// count: the opponent's move may clear the line, or put there something to
/// take.
Set<int> premoveTargets(ChessPosition position, int from) {
  final BoardPiece? piece = position[from];
  if (piece == null) return const <int>{};
  final int row = from ~/ 8;
  final int col = from % 8;
  final Set<int> out = <int>{};
  bool add(int r, int c) {
    if (r < 0 || r > 7 || c < 0 || c > 7) return false;
    out.add(r * 8 + c);
    return true;
  }

  void lines(List<(int, int)> steps) {
    for (final (int dr, int dc) in steps) {
      for (int k = 1; add(row + dr * k, col + dc * k); k++) {}
    }
  }

  const List<(int, int)> straight = [(1, 0), (-1, 0), (0, 1), (0, -1)];
  const List<(int, int)> diagonal = [(1, 1), (1, -1), (-1, 1), (-1, -1)];
  switch (piece.type) {
    case ChessPieceType.pawn:
      final int dir = piece.isWhite ? -1 : 1;
      add(row + dir, col);
      if (row == (piece.isWhite ? 6 : 1)) add(row + 2 * dir, col);
      add(row + dir, col - 1);
      add(row + dir, col + 1);
    case ChessPieceType.knight:
      for (final (int a, int b) in const [(1, 2), (2, 1)]) {
        for (final int x in const [1, -1]) {
          for (final int y in const [1, -1]) {
            add(row + a * x, col + b * y);
          }
        }
      }
    case ChessPieceType.bishop:
      lines(diagonal);
    case ChessPieceType.rook:
      lines(straight);
    case ChessPieceType.queen:
      lines(straight);
      lines(diagonal);
    case ChessPieceType.king:
      for (final (int dr, int dc) in const [...straight, ...diagonal]) {
        add(row + dr, col + dc);
      }
      final CastlingRights c = position.castling;
      if (from == (piece.isWhite ? 60 : 4)) {
        if (piece.isWhite ? c.whiteKing : c.blackKing) out.add(from + 2);
        if (piece.isWhite ? c.whiteQueen : c.blackQueen) out.add(from - 2);
      }
  }
  return out;
}
