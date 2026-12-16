import 'package:chess/core/chess/chess_ai.dart';
import 'package:chess/core/chess/chess_game.dart';
import 'package:flutter_test/flutter_test.dart';

int perft(ChessPosition pos, int depth) {
  final List<ChessMove> moves = pos.legalMoves;
  if (depth == 1) return moves.length;
  int n = 0;
  for (final ChessMove m in moves) {
    n += perft(pos.makeMove(m), depth - 1);
  }
  return n;
}

void main() {
  group('Move generation (perft)', () {
    test('start position', () {
      final ChessPosition p = ChessPosition.initial();
      expect(perft(p, 1), 20);
      expect(perft(p, 2), 400);
      expect(perft(p, 3), 8902);
    });

    test('Kiwipete: castling, en passant, promotions, pins', () {
      final ChessPosition p = ChessPosition.fromFen(
        'r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1',
      );
      expect(perft(p, 1), 48);
      expect(perft(p, 2), 2039);
      expect(perft(p, 3), 97862);
    });

    test('rook endgame with en passant discovered checks', () {
      final ChessPosition p = ChessPosition.fromFen(
        '8/2p5/3p4/KP5r/1R3p1k/8/4P1P1/8 w - - 0 1',
      );
      expect(perft(p, 1), 14);
      expect(perft(p, 2), 191);
      expect(perft(p, 3), 2812);
      expect(perft(p, 4), 43238);
    });

    test('promotions and castling rights', () {
      final ChessPosition p = ChessPosition.fromFen(
        'r3k2r/Pppp1ppp/1b3nbN/nP6/BBP1P3/q4N2/Pp1P2PP/R2Q1RK1 w kq - 0 1',
      );
      expect(perft(p, 1), 6);
      expect(perft(p, 2), 264);
      expect(perft(p, 3), 9467);
    });

    test('position 5', () {
      final ChessPosition p = ChessPosition.fromFen(
        'rnbq1k1r/pp1Pbppp/2p5/8/2B5/8/PPP1NnPP/RNBQK2R w KQ - 1 8',
      );
      expect(perft(p, 1), 44);
      expect(perft(p, 2), 1486);
      expect(perft(p, 3), 62379);
    });
  });

  group('FEN', () {
    test('round trips', () {
      const List<String> fens = [
        kStartFen,
        'r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1',
        '8/8/8/8/8/8/8/K6k b - - 12 70',
      ];
      for (final String fen in fens) {
        expect(ChessPosition.fromFen(fen).fen, fen);
      }
    });

    test('rejects malformed input', () {
      expect(() => ChessPosition.fromFen('nonsense'), throwsFormatException);
      expect(
        () => ChessPosition.fromFen('8/8/8/8/8/8/8 w - - 0 1'),
        throwsFormatException,
      );
    });

    test('uses the UI board indexing (0 = a8, 63 = h1)', () {
      final ChessPosition p = ChessPosition.initial();
      expect(p[0], const BoardPiece(ChessPieceType.rook, PieceSide.black));
      expect(p[60], const BoardPiece(ChessPieceType.king, PieceSide.white));
      expect(squareName(36), 'e4');
      expect(squareFromName('e4'), 36);
    });
  });

  group('Special moves', () {
    test('kingside and queenside castling move the rook', () {
      final ChessGame g = ChessGame(
        fen: 'r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1',
      );
      expect(g.playText('O-O'), isNotNull);
      expect(g.position[squareFromName('g1')]?.type, ChessPieceType.king);
      expect(g.position[squareFromName('f1')]?.type, ChessPieceType.rook);
      expect(g.position[squareFromName('h1')], isNull);
      expect(g.playText('O-O-O'), isNotNull);
      expect(g.position[squareFromName('c8')]?.type, ChessPieceType.king);
      expect(g.position[squareFromName('d8')]?.type, ChessPieceType.rook);
      expect(g.position.castling.fen, '-');
    });

    test('cannot castle out of, through or into check', () {
      // Black rook on f8 attacks f1: white cannot castle kingside.
      final ChessPosition through = ChessPosition.fromFen(
        '4kr2/8/8/8/8/8/8/R3K2R w KQ - 0 1',
      );
      expect(through.parseMove('O-O'), isNull);
      expect(through.parseMove('O-O-O'), isNotNull);

      final ChessGame moved = ChessGame(
        fen: 'r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1',
      );
      moved.playText('Kd1');
      expect(moved.position.castling.fen, 'kq');

      final ChessPosition checked = ChessPosition.fromFen(
        '4r1k1/8/8/8/8/8/8/R3K2R w KQ - 0 1',
      );
      expect(checked.isInCheck(), isTrue);
      expect(checked.parseMove('O-O'), isNull);
      expect(checked.parseMove('O-O-O'), isNull);

      // b1 may be attacked: queenside castling is still legal.
      final ChessPosition b1 = ChessPosition.fromFen(
        '1r2k3/8/8/8/8/8/8/R3K3 w Q - 0 1',
      );
      expect(b1.parseMove('O-O-O'), isNotNull);
    });

    test('moving or losing a rook removes the castling right', () {
      final ChessGame g = ChessGame(
        fen: 'r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1',
      );
      g.playText('Rxa8+');
      expect(g.position.castling.fen, 'Kk');
    });

    test('en passant is available only right after the double push', () {
      final ChessGame g = ChessGame.fromMoves(['e4', 'a6', 'e5', 'd5']);
      final ChessMove? ep = g.position.parseMove('exd6');
      expect(ep, isNotNull);
      expect(ep!.isEnPassant, isTrue);
      g.play(ep);
      expect(g.position[squareFromName('d5')], isNull);
      expect(g.position[squareFromName('d6')]?.type, ChessPieceType.pawn);

      final ChessGame late = ChessGame.fromMoves([
        'e4',
        'a6',
        'e5',
        'd5',
        'Nf3',
        'Nf6',
      ]);
      expect(late.position.parseMove('exd6'), isNull);
    });

    test('en passant that exposes the king is illegal', () {
      final ChessPosition p = ChessPosition.fromFen(
        '8/8/8/K2pP2r/8/8/8/7k w - d6 0 1',
      );
      expect(p.parseMove('exd6'), isNull);
    });

    test('promotion offers four pieces and records SAN', () {
      final ChessGame g = ChessGame(fen: '7k/P7/8/8/8/8/8/K7 w - - 0 1');
      final List<ChessMove> promos = g.position
          .legalMovesFrom(squareFromName('a7'))
          .where((m) => m.promotion != null)
          .toList();
      expect(promos.map((m) => m.promotion).toSet(), {
        ChessPieceType.queen,
        ChessPieceType.rook,
        ChessPieceType.bishop,
        ChessPieceType.knight,
      });
      final PlayedMove? played = g.playText('a8=N');
      expect(played?.san, 'a8=N');
      expect(
        g.position[0],
        const BoardPiece(ChessPieceType.knight, PieceSide.white),
      );
      expect(g.undo(), isTrue);
      expect(g.playText('a8=Q')?.san, 'a8=Q+');
    });

    test('pinned pieces cannot leave the pin line', () {
      final ChessPosition p = ChessPosition.fromFen(
        '4k3/4r3/8/8/8/8/4N3/4K3 w - - 0 1',
      );
      expect(p.legalMovesFrom(squareFromName('e2')), isEmpty);
    });
  });

  group('SAN', () {
    test('disambiguates by file, rank and square', () {
      final ChessPosition files = ChessPosition.fromFen(
        '4k3/8/8/8/8/8/8/R4RK1 w - - 0 1',
      );
      expect(files.toSan(files.parseMove('a1d1')!), 'Rad1');
      final ChessPosition ranks = ChessPosition.fromFen(
        '4k3/R7/8/8/8/8/8/R3K3 w - - 0 1',
      );
      expect(ranks.toSan(ranks.parseMove('a1a4')!), 'R1a4');
      final ChessPosition squares = ChessPosition.fromFen(
        '4k3/8/8/8/Q2Q4/8/8/Q3K3 w - - 0 1',
      );
      expect(squares.toSan(squares.parseMove('a4d1')!), 'Qa4d1');
    });

    test('marks check and mate', () {
      final ChessGame g = ChessGame.fromMoves(['f3', 'e5', 'g4']);
      expect(g.playText('Qh4')?.san, 'Qh4#');
    });
  });

  group('Game results', () {
    test("fool's mate is checkmate for black", () {
      final ChessGame g = ChessGame.fromMoves(['f3', 'e5', 'g4', 'Qh4#']);
      expect(g.result?.reason, GameEndReason.checkmate);
      expect(g.result?.outcome, GameOutcome.blackWins);
      expect(g.playText('a3'), isNull);
    });

    test('stalemate', () {
      final ChessGame s = ChessGame(fen: 'k7/8/1Q6/8/8/8/8/7K w - - 0 1');
      expect(s.playText('Qc7')?.san, isNotNull);
      expect(s.result?.reason, GameEndReason.stalemate);
      expect(s.result?.isDraw, isTrue);
    });

    test('insufficient material', () {
      expect(
        ChessPosition.fromFen('8/8/8/4k3/8/8/8/4K3 w - - 0 1')
            .isInsufficientMaterial,
        isTrue,
      );
      expect(
        ChessPosition.fromFen('8/8/8/4k3/8/8/8/2B1K3 w - - 0 1')
            .isInsufficientMaterial,
        isTrue,
      );
      expect(
        ChessPosition.fromFen('8/8/8/4k3/8/8/8/2N1K3 w - - 0 1')
            .isInsufficientMaterial,
        isTrue,
      );
      // Same-coloured bishops.
      expect(
        ChessPosition.fromFen('8/8/3b4/4k3/8/8/8/2B1K3 w - - 0 1')
            .isInsufficientMaterial,
        isTrue,
      );
      // Opposite-coloured bishops can still mate.
      expect(
        ChessPosition.fromFen('8/8/2b5/4k3/8/8/8/2B1K3 w - - 0 1')
            .isInsufficientMaterial,
        isFalse,
      );
      expect(
        ChessPosition.fromFen('8/8/8/4k3/8/8/4P3/4K3 w - - 0 1')
            .isInsufficientMaterial,
        isFalse,
      );

      final ChessGame g = ChessGame(fen: '8/8/8/4k3/8/8/3r4/4K3 w - - 0 1');
      g.playText('Kxd2');
      expect(g.result?.reason, GameEndReason.insufficientMaterial);
    });

    test('threefold repetition', () {
      final ChessGame g = ChessGame.fromMoves([
        'Nf3', 'Nf6', 'Ng1', 'Ng8', //
        'Nf3', 'Nf6', 'Ng1', 'Ng8',
      ]);
      expect(g.result?.reason, GameEndReason.threefoldRepetition);
      expect(g.undo(), isTrue);
      expect(g.isOver, isFalse);
    });

    test('fifty-move rule', () {
      final ChessGame g = ChessGame(fen: '8/8/8/4k3/8/8/R7/4K3 w - - 99 80');
      g.playText('Ra3');
      expect(g.result?.reason, GameEndReason.fiftyMoveRule);
      final ChessGame reset = ChessGame(
        fen: '8/8/8/4k3/8/8/R3P3/4K3 w - - 99 80',
      );
      reset.playText('e3');
      expect(reset.isOver, isFalse);
      expect(reset.position.halfmoveClock, 0);
    });

    test('resignation, agreement and timeout', () {
      final ChessGame g = ChessGame();
      g.resign(PieceSide.white);
      expect(g.result?.outcome, GameOutcome.blackWins);
      expect(g.result?.reason, GameEndReason.resignation);

      final ChessGame d = ChessGame()..agreeDraw();
      expect(d.result?.isDraw, isTrue);

      final ChessGame t = ChessGame()..flagFall(PieceSide.black);
      expect(t.result?.outcome, GameOutcome.whiteWins);

      final ChessGame lone = ChessGame(fen: '8/8/8/4k3/8/8/8/4K2Q w - - 0 1')
        ..flagFall(PieceSide.white);
      expect(lone.result?.isDraw, isTrue);
    });
  });

  group('History', () {
    test('move pairs, captured pieces and PGN', () {
      final ChessGame g = ChessGame.fromMoves([
        'e4',
        'd5',
        'exd5',
        'Qxd5',
        'Nc3',
      ]);
      expect(g.movePairs.length, 3);
      expect(g.movePairs[1].white, 'exd5');
      expect(g.movePairs[1].black, 'Qxd5');
      expect(g.movePairs[2].black, isNull);
      expect(g.capturedBy(PieceSide.white).single.type, ChessPieceType.pawn);
      expect(g.capturedBy(PieceSide.black).single.type, ChessPieceType.pawn);
      expect(g.pgn, '1. e4 d5 2. exd5 Qxd5 3. Nc3');
    });

    test('undo restores the previous position exactly', () {
      final ChessGame g = ChessGame.fromMoves(['e4', 'e5']);
      final String fen = g.position.fen;
      g.playText('Nf3');
      g.undo();
      expect(g.position.fen, fen);
      expect(g.moves.length, 2);
    });
  });

  group('AI', () {
    test('finds mate in one', () {
      final ChessPosition p = ChessPosition.fromFen(
        '6k1/5ppp/8/8/8/8/5PPP/3R2K1 w - - 0 1',
      );
      final SearchResult r = ChessAi.search(p, AiStrength.medium);
      expect(p.toSan(r.move!), 'Rd8#');
      expect(r.isMate, isTrue);
    });

    test('takes a free queen', () {
      final ChessPosition p = ChessPosition.fromFen(
        '4k3/8/8/3q4/8/8/3R4/4K3 w - - 0 1',
      );
      final SearchResult r = ChessAi.search(p, AiStrength.hard);
      expect(r.move?.uci, 'd2d5');
    });

    test('every level returns a legal move quickly', () {
      final ChessPosition p = ChessPosition.initial();
      for (int level = 0; level < 6; level++) {
        final String? uci = ChessAi.bestMoveUci((p.fen, level));
        expect(p.parseMove(uci!), isNotNull, reason: 'level $level');
      }
    });

    test('forced mate detection', () {
      final ChessPosition p = ChessPosition.fromFen(
        '6k1/5ppp/8/8/8/8/5PPP/3R2K1 w - - 0 1',
      );
      expect(ChessAi.canForceMate(p, 1), isTrue);
      expect(ChessAi.canForceMate(ChessPosition.initial(), 1), isFalse);
    });
  });

  test('the web search never holds the screen for long', () async {
    // Midgame position, strongest level: the search must yield often so
    // the board keeps responding while the AI thinks.
    final ChessGame g = ChessGame();
    for (final String m in <String>[
      'e4',
      'e5',
      'Nf3',
      'Nc6',
      'Bc4',
      'Bc5',
      'c3',
      'Nf6',
      'd4',
      'exd4',
    ]) {
      g.playText(m);
    }
    final Stopwatch gap = Stopwatch()..start();
    int maxGap = 0;
    bool done = false;
    Future<void> watch() async {
      while (!done) {
        await Future<void>.delayed(Duration.zero);
        if (gap.elapsedMilliseconds > maxGap) maxGap = gap.elapsedMilliseconds;
        gap.reset();
      }
    }

    final Future<void> watcher = watch();
    final String? uci = await ChessAi.bestMoveUciAsync(g.position.fen, 5);
    done = true;
    await watcher;
    expect(g.position.parseMove(uci!), isNotNull);
    expect(maxGap, lessThan(400));
  });
}
