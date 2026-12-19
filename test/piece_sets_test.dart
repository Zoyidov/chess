import 'dart:io';

import 'package:chess/core/chess/chess_game.dart';
import 'package:chess/core/state/app_settings.dart';
import 'package:chess/core/theme/app_theme.dart';
import 'package:chess/core/widgets/chess_artwork.dart';
import 'package:chess/features/profile/profile_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget host(AppSettingsController c, Widget home) => AppSettingsScope(
  controller: c,
  child: AnimatedBuilder(
    animation: c,
    builder: (context, _) => MaterialApp(theme: AppTheme.light(), home: home),
  ),
);

void main() {
  test('every piece set has all twelve pictures', () {
    for (final PieceSetType set in PieceSetType.values) {
      final String? folder = set.folder;
      if (folder == null) continue;
      for (final ChessPieceType type in ChessPieceType.values) {
        for (final PieceSide side in PieceSide.values) {
          final String path = pieceAsset(folder, type, side);
          expect(File(path).existsSync(), isTrue, reason: path);
        }
      }
    }
    expect(File('assets/pieces/LICENSES.md').existsSync(), isTrue);
  });

  testWidgets('a piece set chosen in settings is used on the board', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final AppSettingsController settings = AppSettingsController();
    await tester.pumpWidget(host(settings, const SettingsScreen()));
    await tester.pumpAndSettle();

    expect(settings.pieceSet, PieceSetType.standard);
    // One row shows; the rest open with View more.
    expect(find.byKey(const ValueKey('piece-set-pixel')), findsNothing);
    await tester.ensureVisible(find.byKey(const ValueKey('piece-sets-more')));
    await tester.tap(find.byKey(const ValueKey('piece-sets-more')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('piece-set-pixel')));
    await tester.tap(find.byKey(const ValueKey('piece-set-pixel')));
    await tester.pumpAndSettle();
    expect(settings.pieceSet, PieceSetType.pixel);

    await tester.pumpWidget(
      host(
        settings,
        Scaffold(body: ChessBoardWidget(board: defaultStartingBoard())),
      ),
    );
    await tester.pumpAndSettle();
    final Iterable<Image> images = tester.widgetList<Image>(find.byType(Image));
    expect(images, hasLength(32));
    expect(
      images.map((i) => (i.image as AssetImage).assetName),
      contains('assets/pieces/pixel/wK.png'),
    );
    expect(find.byKey(const ValueKey('board-ranks')), findsOneWidget);
  });

  testWidgets('the board shows its file letters and rank numbers', (
    tester,
  ) async {
    final AppSettingsController settings = AppSettingsController();
    Future<void> show({required bool flipped}) => tester.pumpWidget(
      host(
        settings,
        Scaffold(
          body: ChessBoardWidget(
            board: defaultStartingBoard(),
            flipped: flipped,
          ),
        ),
      ),
    );
    await show(flipped: false);
    final Finder labels = find.byKey(const ValueKey('board-ranks'));
    for (final String t in <String>[
      'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', //
      '1', '2', '3', '4', '5', '6', '7', '8',
    ]) {
      expect(
        find.descendant(of: labels, matching: find.text(t)),
        findsOneWidget,
        reason: t,
      );
    }
    final Rect board = tester.getRect(
      find.byKey(const ValueKey('board-surface')),
    );
    // The labels sit outside the board: "a" under its first column and
    // "8" left of its top row, so they never cover a piece.
    final Rect a = tester.getRect(find.text('a'));
    final Rect eight = tester.getRect(find.text('8'));
    final double cell = (board.width - 3) / 8;
    expect(a.top, greaterThanOrEqualTo(board.bottom - 0.5));
    expect(a.center.dx, closeTo(board.left + 1.5 + cell / 2, 1));
    expect(eight.right, lessThanOrEqualTo(board.left + 0.5));
    expect(eight.center.dy, closeTo(board.top + 1.5 + cell / 2, 1));
    // Flipped, "h" and "1" take those places.
    await show(flipped: true);
    expect(
      tester.getRect(find.text('h')).center.dx,
      closeTo(board.left + 1.5 + cell / 2, 1),
    );
    expect(
      tester.getRect(find.text('1')).center.dy,
      closeTo(board.top + 1.5 + cell / 2, 1),
    );
  });

  test('the piece set is saved with the other settings', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    AppSettingsController()
      ..attachStorage(prefs)
      ..setPieceSet(PieceSetType.celtic);
    final AppSettingsController again = AppSettingsController()
      ..attachStorage(prefs);
    expect(again.pieceSet, PieceSetType.celtic);
  });

  testWidgets('new players see the standard (lichess-style) pieces', (
    tester,
  ) async {
    final AppSettingsController settings = AppSettingsController();
    await tester.pumpWidget(
      host(
        settings,
        Scaffold(body: ChessBoardWidget(board: defaultStartingBoard())),
      ),
    );
    await tester.pumpAndSettle();
    final List<String> names = tester
        .widgetList<Image>(find.byType(Image))
        .map((i) => (i.image as AssetImage).assetName)
        .toList();
    expect(names, hasLength(32));
    expect(names, contains('assets/pieces/cburnett/wK.png'));
    expect(names, contains('assets/pieces/cburnett/bN.png'));
  });

  test('old saved settings move from classic to standard once', () async {
    // Saved by an older version: no pieceSetVersion, "classic" by default.
    SharedPreferences.setMockInitialValues(<String, Object>{
      'app_settings_v1': '{"pieceSet":"classic","boardTheme":"wood"}',
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final AppSettingsController old = AppSettingsController()
      ..attachStorage(prefs);
    expect(old.pieceSet, PieceSetType.standard);
    expect(old.boardTheme, BoardThemeType.wood);

    // Classic chosen again on purpose stays classic.
    old.setPieceSet(PieceSetType.classic);
    expect(
      (AppSettingsController()..attachStorage(prefs)).pieceSet,
      PieceSetType.classic,
    );

    // Another old choice is kept as it was.
    SharedPreferences.setMockInitialValues(<String, Object>{
      'app_settings_v1': '{"pieceSet":"fantasy"}',
    });
    prefs = await SharedPreferences.getInstance();
    expect(
      (AppSettingsController()..attachStorage(prefs)).pieceSet,
      PieceSetType.fantasy,
    );
  });

  testWidgets('small boards use the chosen piece set too', (tester) async {
    final AppSettingsController settings = AppSettingsController();
    late final PieceSetImages images;
    await tester.runAsync(() async {
      // Loaded outside the test's fake clock, so the decoding can finish.
      PieceSetImages.clearCache();
      images = PieceSetImages.of('cburnett');
      for (int i = 0; i < 100 && !images.ready; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    expect(images.ready, isTrue);
    expect(images.image(ChessPieceType.king, PieceSide.white), isNotNull);
    await tester.pumpWidget(
      host(settings, const Scaffold(body: MiniChessBoard())),
    );
    final CustomPaint paint = tester.widget<CustomPaint>(
      find.descendant(
        of: find.byType(MiniChessBoard),
        matching: find.byType(CustomPaint),
      ),
    );
    // The painter gets the set's pictures, not the drawn classic pieces.
    expect(paint.painter.toString(), isNotEmpty);
    expect((paint.painter! as dynamic).images, same(images));
  });
}
