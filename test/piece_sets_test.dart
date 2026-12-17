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

double contrast(Color a, Color b) {
  final double la = a.computeLuminance();
  final double lb = b.computeLuminance();
  return (la > lb ? la + 0.05 : lb + 0.05) / (la > lb ? lb + 0.05 : la + 0.05);
}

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

  test('board coordinates are readable on every board theme', () {
    for (final BoardThemeType theme in BoardThemeType.values) {
      final (Color light, Color dark) = theme.colors;
      final (Color onLight, Color onDark) = coordinateColors(theme);
      expect(
        contrast(light, onLight),
        greaterThanOrEqualTo(3),
        reason: '${theme.name} light squares',
      );
      expect(
        contrast(dark, onDark),
        greaterThanOrEqualTo(3),
        reason: '${theme.name} dark squares',
      );
    }
  });

  testWidgets('a piece set chosen in settings is used on the board', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final AppSettingsController settings = AppSettingsController();
    await tester.pumpWidget(host(settings, const SettingsScreen()));
    await tester.pumpAndSettle();

    expect(settings.pieceSet, PieceSetType.classic);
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
    // "a" sits in the bottom-left square and "8" in the top-left one.
    final Rect a = tester.getRect(find.text('a'));
    final Rect eight = tester.getRect(find.text('8'));
    final double cell = (board.width - 3) / 8;
    expect(a.right, lessThan(board.left + cell + 2));
    expect(a.bottom, greaterThan(board.bottom - cell));
    expect(eight.top, lessThan(board.top + cell));
    // Flipped, "h" and "1" take those corners.
    await show(flipped: true);
    expect(
      tester.getRect(find.text('h')).right,
      lessThan(board.left + cell + 2),
    );
    expect(tester.getRect(find.text('1')).top, lessThan(board.top + cell));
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
}
