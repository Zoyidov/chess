import 'package:chess/core/online/memory_online_service.dart';
import 'package:chess/core/online/online_service.dart';
import 'package:chess/core/state/app_settings.dart';
import 'package:chess/core/theme/app_theme.dart';
import 'package:chess/features/match/live_match_screens.dart';
import 'package:chess/features/match/match_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // A small phone, a large phone and a tablet.
  const List<Size> screens = <Size>[
    Size(320, 568),
    Size(412, 915),
    Size(820, 1180),
  ];

  for (final Size screen in screens) {
    testWidgets('the game board fills the screen at $screen', (tester) async {
      tester.view.physicalSize = screen;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final MatchController c = MatchController(mode: GameModeType.friend);
      addTearDown(c.dispose);
      await tester.pumpWidget(
        OnlineScope(
          service: MemoryOnlineService(MemoryOnlineBackend()),
          child: AppSettingsScope(
            controller: AppSettingsController(),
            child: MaterialApp(
              theme: AppTheme.light(),
              home: LiveMatchScreen(controller: c),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final Size board = tester.getSize(
        find.byKey(const ValueKey('board-surface')),
      );
      expect(board.width, board.height);
      // Phones: only a few pixels of margin on each side.
      if (screen.width < 600) {
        expect(board.width, greaterThanOrEqualTo(screen.width - 10));
      } else {
        // Tablets: as large as the screen's height allows.
        expect(board.width, greaterThan(screen.width * 0.85));
        expect(board.height, lessThanOrEqualTo(screen.height * 0.66 + 0.1));
      }
      // The board stays fully on screen, centred.
      final Rect r = tester.getRect(
        find.byKey(const ValueKey('board-surface')),
      );
      expect(r.left, greaterThanOrEqualTo(0));
      expect(r.right, lessThanOrEqualTo(screen.width));
      expect((r.left - (screen.width - r.right)).abs(), lessThan(1));
      expect(find.byKey(const ValueKey('board-ranks')), findsOneWidget);
    });
  }
}
