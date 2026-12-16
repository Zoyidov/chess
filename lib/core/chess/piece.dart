/// Core piece model shared by the rules engine and the board widgets.
///
/// Pure Dart (no Flutter imports) so the engine can run in tests and isolates.
library;

enum ChessPieceType { king, queen, rook, bishop, knight, pawn }

enum PieceSide {
  white,
  black;

  PieceSide get opposite =>
      this == PieceSide.white ? PieceSide.black : PieceSide.white;
}

class BoardPiece {
  const BoardPiece(this.type, this.side);

  final ChessPieceType type;
  final PieceSide side;

  bool get isWhite => side == PieceSide.white;

  /// FEN letter: uppercase for white, lowercase for black.
  String get fenChar {
    final String c = switch (type) {
      ChessPieceType.king => 'k',
      ChessPieceType.queen => 'q',
      ChessPieceType.rook => 'r',
      ChessPieceType.bishop => 'b',
      ChessPieceType.knight => 'n',
      ChessPieceType.pawn => 'p',
    };
    return isWhite ? c.toUpperCase() : c;
  }

  /// Unicode chess glyph (used for captured-piece strips).
  String get symbol {
    const List<String> white = ['♔', '♕', '♖', '♗', '♘', '♙'];
    const List<String> black = ['♚', '♛', '♜', '♝', '♞', '♟'];
    return (isWhite ? white : black)[type.index];
  }

  static BoardPiece? fromFenChar(String c) {
    final PieceSide side =
        c == c.toUpperCase() ? PieceSide.white : PieceSide.black;
    final ChessPieceType? type = switch (c.toLowerCase()) {
      'k' => ChessPieceType.king,
      'q' => ChessPieceType.queen,
      'r' => ChessPieceType.rook,
      'b' => ChessPieceType.bishop,
      'n' => ChessPieceType.knight,
      'p' => ChessPieceType.pawn,
      _ => null,
    };
    return type == null ? null : BoardPiece(type, side);
  }

  @override
  bool operator ==(Object other) =>
      other is BoardPiece && other.type == type && other.side == side;

  @override
  int get hashCode => Object.hash(type, side);

  @override
  String toString() => fenChar;
}

/// Standard relative values in centipawns (king is 0: never captured).
int pieceValue(ChessPieceType type) => switch (type) {
      ChessPieceType.pawn => 100,
      ChessPieceType.knight => 320,
      ChessPieceType.bishop => 330,
      ChessPieceType.rook => 500,
      ChessPieceType.queen => 900,
      ChessPieceType.king => 0,
    };
