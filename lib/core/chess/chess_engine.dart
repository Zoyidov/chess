/// Chess rules engine: positions, legal move generation, SAN and FEN.
///
/// Board indexing matches the UI: a 64-element row-major list where
/// `0 = a8`, `7 = h8`, `56 = a1`, `63 = h1`.
library;

import 'piece.dart';

export 'piece.dart';

const String kStartFen =
    'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1';

int squareRow(int sq) => sq ~/ 8;
int squareCol(int sq) => sq % 8;
bool _onBoard(int row, int col) => row >= 0 && row < 8 && col >= 0 && col < 8;

/// `e4` -> 36.
int squareFromName(String name) {
  final int col = name.codeUnitAt(0) - 'a'.codeUnitAt(0);
  final int rank = int.parse(name.substring(1, 2));
  return (8 - rank) * 8 + col;
}

/// 36 -> `e4`.
String squareName(int sq) => '${'abcdefgh'[squareCol(sq)]}${8 - squareRow(sq)}';

/// A single chess move. Equality ignores the derived flags.
class ChessMove {
  const ChessMove({
    required this.from,
    required this.to,
    required this.piece,
    this.captured,
    this.promotion,
    this.isEnPassant = false,
    this.isCastle = false,
    this.isDoublePush = false,
  });

  final int from;
  final int to;
  final BoardPiece piece;
  final BoardPiece? captured;
  final ChessPieceType? promotion;
  final bool isEnPassant;
  final bool isCastle;
  final bool isDoublePush;

  bool get isCapture => captured != null;
  bool get isKingsideCastle => isCastle && to > from;

  /// Long algebraic (UCI) notation, e.g. `e2e4`, `e7e8q`.
  String get uci {
    final String promo = switch (promotion) {
      null => '',
      ChessPieceType.queen => 'q',
      ChessPieceType.rook => 'r',
      ChessPieceType.bishop => 'b',
      ChessPieceType.knight => 'n',
      _ => '',
    };
    return '${squareName(from)}${squareName(to)}$promo';
  }

  @override
  bool operator ==(Object other) =>
      other is ChessMove &&
      other.from == from &&
      other.to == to &&
      other.promotion == promotion;

  @override
  int get hashCode => Object.hash(from, to, promotion);

  @override
  String toString() => uci;
}

/// Castling availability flags.
class CastlingRights {
  const CastlingRights({
    this.whiteKing = false,
    this.whiteQueen = false,
    this.blackKing = false,
    this.blackQueen = false,
  });

  static const CastlingRights all = CastlingRights(
    whiteKing: true,
    whiteQueen: true,
    blackKing: true,
    blackQueen: true,
  );

  final bool whiteKing;
  final bool whiteQueen;
  final bool blackKing;
  final bool blackQueen;

  CastlingRights copyWith({
    bool? whiteKing,
    bool? whiteQueen,
    bool? blackKing,
    bool? blackQueen,
  }) => CastlingRights(
    whiteKing: whiteKing ?? this.whiteKing,
    whiteQueen: whiteQueen ?? this.whiteQueen,
    blackKing: blackKing ?? this.blackKing,
    blackQueen: blackQueen ?? this.blackQueen,
  );

  String get fen {
    final StringBuffer b = StringBuffer();
    if (whiteKing) b.write('K');
    if (whiteQueen) b.write('Q');
    if (blackKing) b.write('k');
    if (blackQueen) b.write('q');
    return b.isEmpty ? '-' : b.toString();
  }
}

const List<(int, int)> _knightSteps = [
  (-2, -1),
  (-2, 1),
  (-1, -2),
  (-1, 2),
  (1, -2),
  (1, 2),
  (2, -1),
  (2, 1),
];
const List<(int, int)> _kingSteps = [
  (-1, -1),
  (-1, 0),
  (-1, 1),
  (0, -1),
  (0, 1),
  (1, -1),
  (1, 0),
  (1, 1),
];
const List<(int, int)> _rookDirs = [(-1, 0), (1, 0), (0, -1), (0, 1)];
const List<(int, int)> _bishopDirs = [(-1, -1), (-1, 1), (1, -1), (1, 1)];

const List<ChessPieceType> _promotionTypes = [
  ChessPieceType.queen,
  ChessPieceType.rook,
  ChessPieceType.bishop,
  ChessPieceType.knight,
];

/// Immutable chess position. [makeMove] returns a new position.
class ChessPosition {
  ChessPosition._(
    this._board, {
    required this.sideToMove,
    required this.castling,
    required this.enPassant,
    required this.halfmoveClock,
    required this.fullmoveNumber,
  });

  factory ChessPosition.initial() => ChessPosition.fromFen(kStartFen);

  /// Parses a FEN string. Throws [FormatException] on malformed input.
  factory ChessPosition.fromFen(String fen) {
    final List<String> parts = fen.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.length < 2) {
      throw FormatException('Invalid FEN: $fen');
    }
    final List<BoardPiece?> board = List<BoardPiece?>.filled(64, null);
    final List<String> rows = parts[0].split('/');
    if (rows.length != 8) throw FormatException('Invalid FEN rows: $fen');
    for (int r = 0; r < 8; r++) {
      int c = 0;
      for (final String ch in rows[r].split('')) {
        final int? empty = int.tryParse(ch);
        if (empty != null) {
          c += empty;
        } else {
          final BoardPiece? piece = BoardPiece.fromFenChar(ch);
          if (piece == null || c > 7) {
            throw FormatException('Invalid FEN piece "$ch": $fen');
          }
          board[r * 8 + c] = piece;
          c++;
        }
      }
      if (c != 8) throw FormatException('Invalid FEN row length: $fen');
    }
    final PieceSide side = parts[1] == 'b' ? PieceSide.black : PieceSide.white;
    final String c = parts.length > 2 ? parts[2] : '-';
    final CastlingRights rights = CastlingRights(
      whiteKing: c.contains('K'),
      whiteQueen: c.contains('Q'),
      blackKing: c.contains('k'),
      blackQueen: c.contains('q'),
    );
    final String ep = parts.length > 3 ? parts[3] : '-';
    return ChessPosition._(
      board,
      sideToMove: side,
      castling: rights,
      enPassant: ep == '-' ? null : squareFromName(ep),
      halfmoveClock: parts.length > 4 ? int.tryParse(parts[4]) ?? 0 : 0,
      fullmoveNumber: parts.length > 5 ? int.tryParse(parts[5]) ?? 1 : 1,
    );
  }

  final List<BoardPiece?> _board;
  final PieceSide sideToMove;
  final CastlingRights castling;

  /// Square a pawn may capture onto en passant (set after any double push).
  final int? enPassant;
  final int halfmoveClock;
  final int fullmoveNumber;

  BoardPiece? operator [](int sq) => _board[sq];

  /// Copy of the board for the UI.
  List<BoardPiece?> get board => List<BoardPiece?>.unmodifiable(_board);

  int? kingSquare(PieceSide side) {
    for (int i = 0; i < 64; i++) {
      final BoardPiece? p = _board[i];
      if (p != null && p.type == ChessPieceType.king && p.side == side) {
        return i;
      }
    }
    return null;
  }

  /// Whether [sq] is attacked by any piece of [by].
  bool isSquareAttacked(int sq, PieceSide by) {
    final int row = squareRow(sq);
    final int col = squareCol(sq);

    // Pawns: a white pawn attacks diagonally upwards (towards row 0).
    final int pawnRow = by == PieceSide.white ? row + 1 : row - 1;
    for (final int dc in const [-1, 1]) {
      if (_onBoard(pawnRow, col + dc)) {
        final BoardPiece? p = _board[pawnRow * 8 + col + dc];
        if (p != null && p.side == by && p.type == ChessPieceType.pawn) {
          return true;
        }
      }
    }
    for (final (int dr, int dc) in _knightSteps) {
      if (_onBoard(row + dr, col + dc)) {
        final BoardPiece? p = _board[(row + dr) * 8 + col + dc];
        if (p != null && p.side == by && p.type == ChessPieceType.knight) {
          return true;
        }
      }
    }
    for (final (int dr, int dc) in _kingSteps) {
      if (_onBoard(row + dr, col + dc)) {
        final BoardPiece? p = _board[(row + dr) * 8 + col + dc];
        if (p != null && p.side == by && p.type == ChessPieceType.king) {
          return true;
        }
      }
    }
    bool slides(List<(int, int)> dirs, ChessPieceType kind) {
      for (final (int dr, int dc) in dirs) {
        int r = row + dr;
        int c = col + dc;
        while (_onBoard(r, c)) {
          final BoardPiece? p = _board[r * 8 + c];
          if (p != null) {
            if (p.side == by &&
                (p.type == kind || p.type == ChessPieceType.queen)) {
              return true;
            }
            break;
          }
          r += dr;
          c += dc;
        }
      }
      return false;
    }

    return slides(_rookDirs, ChessPieceType.rook) ||
        slides(_bishopDirs, ChessPieceType.bishop);
  }

  bool isInCheck([PieceSide? side]) {
    final PieceSide s = side ?? sideToMove;
    final int? k = kingSquare(s);
    return k != null && isSquareAttacked(k, s.opposite);
  }

  /// Moves that obey piece movement but may leave the own king in check.
  List<ChessMove> _pseudoLegalMoves() {
    final List<ChessMove> moves = <ChessMove>[];
    final PieceSide us = sideToMove;
    for (int from = 0; from < 64; from++) {
      final BoardPiece? piece = _board[from];
      if (piece == null || piece.side != us) continue;
      final int row = squareRow(from);
      final int col = squareCol(from);

      void addStep(int r, int c) {
        if (!_onBoard(r, c)) return;
        final int to = r * 8 + c;
        final BoardPiece? target = _board[to];
        if (target == null || target.side != us) {
          moves.add(
            ChessMove(from: from, to: to, piece: piece, captured: target),
          );
        }
      }

      void addSlides(List<(int, int)> dirs) {
        for (final (int dr, int dc) in dirs) {
          int r = row + dr;
          int c = col + dc;
          while (_onBoard(r, c)) {
            final int to = r * 8 + c;
            final BoardPiece? target = _board[to];
            if (target == null) {
              moves.add(ChessMove(from: from, to: to, piece: piece));
            } else {
              if (target.side != us) {
                moves.add(
                  ChessMove(from: from, to: to, piece: piece, captured: target),
                );
              }
              break;
            }
            r += dr;
            c += dc;
          }
        }
      }

      switch (piece.type) {
        case ChessPieceType.pawn:
          _addPawnMoves(moves, from, piece);
        case ChessPieceType.knight:
          for (final (int dr, int dc) in _knightSteps) {
            addStep(row + dr, col + dc);
          }
        case ChessPieceType.bishop:
          addSlides(_bishopDirs);
        case ChessPieceType.rook:
          addSlides(_rookDirs);
        case ChessPieceType.queen:
          addSlides(_rookDirs);
          addSlides(_bishopDirs);
        case ChessPieceType.king:
          for (final (int dr, int dc) in _kingSteps) {
            addStep(row + dr, col + dc);
          }
          _addCastling(moves, from, piece);
      }
    }
    return moves;
  }

  void _addPawnMoves(List<ChessMove> moves, int from, BoardPiece pawn) {
    final int dir = pawn.isWhite ? -1 : 1;
    final int startRow = pawn.isWhite ? 6 : 1;
    final int promoRow = pawn.isWhite ? 0 : 7;
    final int row = squareRow(from);
    final int col = squareCol(from);

    void add(
      int to, {
      BoardPiece? captured,
      bool ep = false,
      bool dbl = false,
    }) {
      if (squareRow(to) == promoRow) {
        for (final ChessPieceType t in _promotionTypes) {
          moves.add(
            ChessMove(
              from: from,
              to: to,
              piece: pawn,
              captured: captured,
              promotion: t,
            ),
          );
        }
      } else {
        moves.add(
          ChessMove(
            from: from,
            to: to,
            piece: pawn,
            captured: captured,
            isEnPassant: ep,
            isDoublePush: dbl,
          ),
        );
      }
    }

    final int r1 = row + dir;
    if (_onBoard(r1, col) && _board[r1 * 8 + col] == null) {
      add(r1 * 8 + col);
      final int r2 = row + 2 * dir;
      if (row == startRow && _board[r2 * 8 + col] == null) {
        add(r2 * 8 + col, dbl: true);
      }
    }
    for (final int dc in const [-1, 1]) {
      final int c = col + dc;
      if (!_onBoard(r1, c)) continue;
      final int to = r1 * 8 + c;
      final BoardPiece? target = _board[to];
      if (target != null && target.side != pawn.side) {
        add(to, captured: target);
      } else if (target == null && to == enPassant) {
        final BoardPiece? victim = _board[row * 8 + c];
        if (victim != null &&
            victim.type == ChessPieceType.pawn &&
            victim.side != pawn.side) {
          add(to, captured: victim, ep: true);
        }
      }
    }
  }

  void _addCastling(List<ChessMove> moves, int from, BoardPiece king) {
    final bool white = king.isWhite;
    final int home = white ? 60 : 4; // e1 / e8
    if (from != home) return;
    final PieceSide them = king.side.opposite;
    if (isSquareAttacked(home, them)) return;
    final BoardPiece rook = BoardPiece(ChessPieceType.rook, king.side);

    final bool canKing = white ? castling.whiteKing : castling.blackKing;
    if (canKing &&
        _board[home + 3] == rook &&
        _board[home + 1] == null &&
        _board[home + 2] == null &&
        !isSquareAttacked(home + 1, them) &&
        !isSquareAttacked(home + 2, them)) {
      moves.add(
        ChessMove(from: home, to: home + 2, piece: king, isCastle: true),
      );
    }
    final bool canQueen = white ? castling.whiteQueen : castling.blackQueen;
    if (canQueen &&
        _board[home - 4] == rook &&
        _board[home - 1] == null &&
        _board[home - 2] == null &&
        _board[home - 3] == null &&
        !isSquareAttacked(home - 1, them) &&
        !isSquareAttacked(home - 2, them)) {
      moves.add(
        ChessMove(from: home, to: home - 2, piece: king, isCastle: true),
      );
    }
  }

  List<ChessMove>? _legalCache;

  /// All legal moves for the side to move.
  List<ChessMove> get legalMoves {
    return _legalCache ??= List<ChessMove>.unmodifiable(
      _pseudoLegalMoves().where((m) {
        final ChessPosition next = makeMove(m);
        return !next.isInCheck(sideToMove);
      }),
    );
  }

  List<ChessMove> legalMovesFrom(int from) =>
      legalMoves.where((m) => m.from == from).toList();

  bool isLegal(ChessMove move) => legalMoves.contains(move);

  /// Applies [move] (assumed pseudo-legal) and returns the new position.
  ChessPosition makeMove(ChessMove move) {
    final List<BoardPiece?> b = List<BoardPiece?>.of(_board);
    final BoardPiece piece = b[move.from]!;
    b[move.from] = null;
    if (move.isEnPassant) {
      b[squareRow(move.from) * 8 + squareCol(move.to)] = null;
    }
    b[move.to] = move.promotion != null
        ? BoardPiece(move.promotion!, piece.side)
        : piece;
    if (move.isCastle) {
      final bool kingside = move.to > move.from;
      final int rookFrom = kingside ? move.from + 3 : move.from - 4;
      final int rookTo = kingside ? move.from + 1 : move.from - 1;
      b[rookTo] = b[rookFrom];
      b[rookFrom] = null;
    }

    CastlingRights rights = castling;
    if (piece.type == ChessPieceType.king) {
      rights = piece.isWhite
          ? rights.copyWith(whiteKing: false, whiteQueen: false)
          : rights.copyWith(blackKing: false, blackQueen: false);
    }
    for (final int sq in [move.from, move.to]) {
      switch (sq) {
        case 63:
          rights = rights.copyWith(whiteKing: false);
        case 56:
          rights = rights.copyWith(whiteQueen: false);
        case 7:
          rights = rights.copyWith(blackKing: false);
        case 0:
          rights = rights.copyWith(blackQueen: false);
      }
    }

    final bool resetClock =
        piece.type == ChessPieceType.pawn || move.captured != null;
    return ChessPosition._(
      b,
      sideToMove: sideToMove.opposite,
      castling: rights,
      enPassant: move.isDoublePush ? (move.from + move.to) ~/ 2 : null,
      halfmoveClock: resetClock ? 0 : halfmoveClock + 1,
      fullmoveNumber: sideToMove == PieceSide.black
          ? fullmoveNumber + 1
          : fullmoveNumber,
    );
  }

  /// Passes the turn without moving (used by the AI for threat detection).
  ChessPosition get nullMove => ChessPosition._(
    List<BoardPiece?>.of(_board),
    sideToMove: sideToMove.opposite,
    castling: castling,
    enPassant: null,
    halfmoveClock: halfmoveClock,
    fullmoveNumber: fullmoveNumber,
  );

  bool get isCheckmate => legalMoves.isEmpty && isInCheck();
  bool get isStalemate => legalMoves.isEmpty && !isInCheck();

  /// True when neither side can possibly deliver mate.
  bool get isInsufficientMaterial {
    final List<int> minorsWhite = [];
    final List<int> minorsBlack = [];
    final List<int> bishopColors = [];
    for (int i = 0; i < 64; i++) {
      final BoardPiece? p = _board[i];
      if (p == null || p.type == ChessPieceType.king) continue;
      switch (p.type) {
        case ChessPieceType.pawn:
        case ChessPieceType.rook:
        case ChessPieceType.queen:
          return false;
        case ChessPieceType.bishop:
          bishopColors.add((squareRow(i) + squareCol(i)) % 2);
          (p.isWhite ? minorsWhite : minorsBlack).add(i);
        case ChessPieceType.knight:
          (p.isWhite ? minorsWhite : minorsBlack).add(-1);
        case ChessPieceType.king:
          break;
      }
    }
    final int total = minorsWhite.length + minorsBlack.length;
    if (total <= 1) return true; // K v K, K+minor v K
    // Only bishops, all on the same colour: no mate possible.
    final bool onlyBishops =
        !minorsWhite.contains(-1) && !minorsBlack.contains(-1);
    return onlyBishops && bishopColors.toSet().length == 1;
  }

  /// Whether [side] has nothing but its king.
  bool hasOnlyKing(PieceSide side) {
    for (final BoardPiece? p in _board) {
      if (p != null && p.side == side && p.type != ChessPieceType.king) {
        return false;
      }
    }
    return true;
  }

  /// Key used for threefold repetition: placement, side, castling and a
  /// real en-passant possibility.
  String get repetitionKey {
    final bool epReal =
        enPassant != null && legalMoves.any((m) => m.isEnPassant);
    return '${_placementFen()} ${sideToMove == PieceSide.white ? 'w' : 'b'} '
        '${castling.fen} ${epReal ? squareName(enPassant!) : '-'}';
  }

  String _placementFen() {
    final StringBuffer b = StringBuffer();
    for (int r = 0; r < 8; r++) {
      int empty = 0;
      for (int c = 0; c < 8; c++) {
        final BoardPiece? p = _board[r * 8 + c];
        if (p == null) {
          empty++;
        } else {
          if (empty > 0) b.write(empty);
          empty = 0;
          b.write(p.fenChar);
        }
      }
      if (empty > 0) b.write(empty);
      if (r < 7) b.write('/');
    }
    return b.toString();
  }

  String get fen =>
      '${_placementFen()} ${sideToMove == PieceSide.white ? 'w' : 'b'} '
      '${castling.fen} ${enPassant == null ? '-' : squareName(enPassant!)} '
      '$halfmoveClock $fullmoveNumber';

  /// Standard Algebraic Notation for a legal [move] in this position.
  String toSan(ChessMove move) {
    final StringBuffer san = StringBuffer();
    if (move.isCastle) {
      san.write(move.to > move.from ? 'O-O' : 'O-O-O');
    } else if (move.piece.type == ChessPieceType.pawn) {
      if (move.isCapture) {
        san.write('abcdefgh'[squareCol(move.from)]);
        san.write('x');
      }
      san.write(squareName(move.to));
      if (move.promotion != null) {
        san.write('=${BoardPiece(move.promotion!, PieceSide.white).fenChar}');
      }
    } else {
      san.write(move.piece.fenChar.toUpperCase());
      final List<ChessMove> rivals = legalMoves
          .where(
            (m) =>
                m.to == move.to &&
                m.from != move.from &&
                m.piece.type == move.piece.type,
          )
          .toList();
      if (rivals.isNotEmpty) {
        final bool sameFile = rivals.any(
          (m) => squareCol(m.from) == squareCol(move.from),
        );
        final bool sameRank = rivals.any(
          (m) => squareRow(m.from) == squareRow(move.from),
        );
        if (!sameFile) {
          san.write('abcdefgh'[squareCol(move.from)]);
        } else if (!sameRank) {
          san.write(8 - squareRow(move.from));
        } else {
          san.write(squareName(move.from));
        }
      }
      if (move.isCapture) san.write('x');
      san.write(squareName(move.to));
    }
    final ChessPosition next = makeMove(move);
    if (next.isInCheck()) {
      san.write(next.legalMoves.isEmpty ? '#' : '+');
    }
    return san.toString();
  }

  /// Finds the legal move written as [san] (`Nf3`, `exd5`, `O-O`, `e8=Q#`)
  /// or as UCI (`e2e4`). Returns null if no legal move matches.
  ChessMove? parseMove(String text) {
    final String clean = text
        .trim()
        .replaceAll(RegExp(r'[+#!?]'), '')
        .replaceAll('0-0-0', 'O-O-O')
        .replaceAll('0-0', 'O-O');
    final bool looksUci = RegExp(r'^[a-h][1-8][a-h][1-8][qrbn]?$')
        .hasMatch(clean);
    for (final ChessMove m in legalMoves) {
      if (looksUci && m.uci == clean) return m;
      if (toSan(m).replaceAll(RegExp(r'[+#]'), '') == clean) return m;
    }
    return null;
  }
}
