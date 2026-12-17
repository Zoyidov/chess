import 'dart:math' as math;

import 'package:chess/core/chess/chess_game.dart';
import 'package:chess/core/chess/move_quality.dart';
import 'package:chess/core/online/memory_online_service.dart';
import 'package:chess/core/online/online_game_logic.dart';
import 'package:chess/core/online/online_models.dart';
import 'package:chess/core/state/app_settings.dart';
import 'package:chess/core/theme/app_theme.dart';
import 'package:chess/core/widgets/chess_artwork.dart';
import 'package:chess/features/match/live_match_screens.dart';
import 'package:chess/features/match/match_controller.dart';
import 'package:chess/features/match/match_setup_screens.dart';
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
  group('colour before a game', () {
    test('white, black and random give the asked colour', () {
      expect(SideChoice.white.resolve(), PieceSide.white);
      expect(SideChoice.black.resolve(), PieceSide.black);
      final Set<PieceSide> drawn = {
        for (int i = 0; i < 40; i++) SideChoice.random.resolve(math.Random(i)),
      };
      expect(drawn, PieceSide.values.toSet());
      expect(SideChoice.parse('black'), SideChoice.black);
      // Rooms from older versions have no choice and stay random.
      expect(SideChoice.parse(null), SideChoice.random);
    });

    test('a challenge and a game code give the creator their colour', () async {
      final MemoryOnlineBackend backend = MemoryOnlineBackend();
      final MemoryOnlineService bob = MemoryOnlineService(
        backend,
        signedInAs: 'bob',
      );
      final MemoryOnlineService alice = MemoryOnlineService(
        backend,
        signedInAs: 'alice',
      );
      final String id = await bob.challenge(
        'alice',
        const TimeControl(10),
        side: SideChoice.black,
      );
      expect(backend.games[id]!['black'], 'bob');
      expect(backend.games[id]!['white'], 'alice');

      final String code = await bob.createRoom(
        const TimeControl(10),
        side: SideChoice.white,
      );
      final String game = await alice.joinRoom(code);
      expect(backend.games[game]!['white'], 'bob');
      expect(backend.games[game]!['black'], 'alice');
    });

    testWidgets('the AI screen saves the colour and the game uses it', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final AppSettingsController settings = AppSettingsController();
      await tester.pumpWidget(host(settings, const AiDifficultyScreen()));
      await tester.pumpAndSettle();
      final Finder black = find.byKey(const ValueKey('side-black'));
      await tester.ensureVisible(black);
      await tester.tap(black);
      await tester.pumpAndSettle();
      expect(settings.sideChoice, SideChoice.black);

      await tester.pumpWidget(
        host(
          settings,
          LiveMatchScreen(
            mode: GameModeType.ai,
            moveQuality: MoveQualityTracker(classifier: (_, _) async => null),
          ),
        ),
      );
      await tester.pump();
      final dynamic state = tester.state(find.byType(LiveMatchScreen));
      final MatchController c = state.c as MatchController;
      expect(c.humanSide, PieceSide.black);
      // Playing black, the board is turned so black is at the bottom.
      expect(c.bottomSide, PieceSide.black);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
    });
  });

  group('board look', () {
    testWidgets('the board and pieces change from the game menu', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final AppSettingsController settings = AppSettingsController();
      final MatchController c = MatchController(mode: GameModeType.friend);
      addTearDown(c.dispose);
      await tester.pumpWidget(host(settings, LiveMatchScreen(controller: c)));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('toolbar-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('menu-board-look')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('appearance-sheet')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('board-theme-wood')));
      await tester.pumpAndSettle();
      expect(settings.boardTheme, BoardThemeType.wood);

      await tester.tap(find.byKey(const ValueKey('piece-sets-more')));
      await tester.pumpAndSettle();
      final Finder celtic = find.byKey(const ValueKey('piece-set-celtic'));
      await tester.ensureVisible(celtic);
      await tester.tap(celtic);
      await tester.pumpAndSettle();
      expect(settings.pieceSet, PieceSetType.celtic);

      final Finder slider = find.byKey(const ValueKey('piece-size-slider'));
      await tester.ensureVisible(slider);
      await tester.pumpAndSettle();
      await tester.drag(slider, const Offset(400, 0));
      await tester.pumpAndSettle();
      expect(settings.pieceScale, AppSettingsController.maxPieceScale);
      expect(find.text('120%'), findsWidgets);

      // The game board behind the sheet shows the change.
      final ChessBoardWidget board = tester.widget(
        find.byKey(const ValueKey('live-board')),
      );
      expect(board.boardTheme, BoardThemeType.wood);
      expect(find.byKey(const ValueKey('piece-scaled')), findsWidgets);
      expect(
        tester
            .widgetList<Image>(find.byType(Image))
            .map((i) => (i.image as AssetImage).assetName),
        contains('assets/pieces/celtic/wK.png'),
      );
    });

    testWidgets('the profile settings show the piece size', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final AppSettingsController settings = AppSettingsController();
      await tester.pumpWidget(host(settings, const SettingsScreen()));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('piece-size-slider')), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
    });

    test('the piece size and colour are saved and kept in range', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      AppSettingsController()
        ..attachStorage(prefs)
        ..setPieceScale(0.9)
        ..setSideChoice(SideChoice.random);
      final AppSettingsController again = AppSettingsController()
        ..attachStorage(prefs);
      expect(again.pieceScale, 0.9);
      expect(again.sideChoice, SideChoice.random);
      again.setPieceScale(5);
      expect(again.pieceScale, AppSettingsController.maxPieceScale);
    });
  });

  test('colorsFor gives the asker their colour', () {
    const PlayerProfile a = PlayerProfile(uid: 'a', displayName: 'A');
    const PlayerProfile b = PlayerProfile(uid: 'b', displayName: 'B');
    expect(colorsFor(a, b, SideChoice.white).$1.uid, 'a');
    expect(colorsFor(a, b, SideChoice.black).$1.uid, 'b');
  });
}
