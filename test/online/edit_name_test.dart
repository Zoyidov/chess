import 'package:chess/core/online/memory_online_service.dart';
import 'package:chess/core/online/online_service.dart';
import 'package:chess/core/state/app_settings.dart';
import 'package:chess/core/theme/app_theme.dart';
import 'package:chess/features/profile/profile_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FailingService extends MemoryOnlineService {
  _FailingService(super.backend);

  @override
  Future<void> updateDisplayName(String name) async =>
      throw const OnlineException('network');
}

Future<MemoryOnlineService> _open(
  WidgetTester tester,
  MemoryOnlineService svc,
) async {
  await tester.binding.setSurfaceSize(const Size(390, 900));
  if (!svc.isSignedIn) {
    await svc.signUpWithEmail('Ali', 'ali@example.com', 'secret1');
  }
  await tester.pumpWidget(
    OnlineScope(
      service: svc,
      child: AppSettingsScope(
        controller: AppSettingsController(),
        child: MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: TextButton(
                  key: const ValueKey('open'),
                  onPressed: () => showEditNameDialog(context, svc.profile!),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.byKey(const ValueKey('open')));
  await tester.pumpAndSettle();
  expect(find.byKey(const ValueKey('edit-name-sheet')), findsOneWidget);
  return svc;
}

void main() {
  testWidgets('closing the name sheet throws no errors', (tester) async {
    await _open(tester, MemoryOnlineService(MemoryOnlineBackend()));
    await tester.enterText(find.byKey(const ValueKey('name-field')), 'Vali');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('cancel-name')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('edit-name-sheet')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a bad name shows why and cannot be saved', (tester) async {
    final MemoryOnlineService svc = await _open(
      tester,
      MemoryOnlineService(MemoryOnlineBackend()),
    );
    final Finder field = find.byKey(const ValueKey('name-field'));
    await tester.enterText(field, 'A');
    await tester.pump();
    expect(find.byKey(const ValueKey('name-error')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('save-name')));
    await tester.pumpAndSettle();
    expect(svc.profile!.displayName, 'Ali');

    await tester.enterText(field, 'Ali <script>');
    await tester.pump();
    expect(find.byKey(const ValueKey('name-error')), findsOneWidget);

    await tester.enterText(field, 'x' * 25);
    await tester.pump();
    expect(find.text('25/24'), findsOneWidget);
    expect(find.byKey(const ValueKey('name-error')), findsOneWidget);
  });

  testWidgets('a good name is saved and the sheet closes', (tester) async {
    final MemoryOnlineService svc = await _open(
      tester,
      MemoryOnlineService(MemoryOnlineBackend()),
    );
    await tester.enterText(
      find.byKey(const ValueKey('name-field')),
      '  Nur   Muxammad ',
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('name-error')), findsNothing);
    expect(find.text('Nur Muxammad'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('save-name')));
    await tester.pumpAndSettle();
    expect(svc.profile!.displayName, 'Nur Muxammad');
    expect(find.byKey(const ValueKey('edit-name-sheet')), findsNothing);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a server error stays in the sheet', (tester) async {
    await _open(tester, _FailingService(MemoryOnlineBackend()));
    await tester.enterText(find.byKey(const ValueKey('name-field')), 'Vali');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('save-name')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('edit-name-sheet')), findsOneWidget);
    expect(find.byKey(const ValueKey('name-error')), findsOneWidget);
  });
}
