import 'package:chess/core/online/memory_online_service.dart';
import 'package:chess/core/online/online_service.dart';
import 'package:chess/core/online/username.dart';
import 'package:flutter_test/flutter_test.dart';

Matcher _fails(String code) => throwsA(
  isA<OnlineException>().having((OnlineException e) => e.code, 'code', code),
);

void main() {
  test('a name is compared without case or outer spaces', () {
    expect(usernameKey('  Alice '), 'alice');
    expect(usernameKey(''), isNull);
    expect(usernameKey('a/b'), isNull);
    expect(usernameKey('.'), isNull);
    expect(nameCandidates('Ali').take(3).toList(), <String>[
      'Ali',
      'Ali 2',
      'Ali 3',
    ]);
  });

  test('two accounts cannot sign up with the same name', () async {
    final MemoryOnlineBackend backend = MemoryOnlineBackend();
    await MemoryOnlineService(backend)
        .signUpWithPhone('Alice', '912719555', 'secret1');
    await expectLater(
      MemoryOnlineService(backend)
          .signUpWithPhone('ALICE', '901234567', 'secret1'),
      _fails('name-taken'),
    );
    // The failed sign-up left the phone number free.
    await MemoryOnlineService(backend)
        .signUpWithPhone('Bob', '901234567', 'secret1');
  });

  test(
    'renaming to a taken name fails, and a rename frees the old one',
    () async {
      final MemoryOnlineBackend backend = MemoryOnlineBackend();
      final MemoryOnlineService alice = MemoryOnlineService(backend);
      await alice.signUpWithPhone('Alice', '912719555', 'secret1');
      final MemoryOnlineService bob = MemoryOnlineService(backend);
      await bob.signUpWithPhone('Bob', '901234567', 'secret1');

      await expectLater(bob.updateDisplayName('alice'), _fails('name-taken'));

      await alice.updateDisplayName('Alicia');
      await bob.updateDisplayName('Alice');
      expect(backend.usernames['alice'], isNotNull);
      expect(backend.usernames['alicia'], isNotNull);
      expect(backend.usernames.containsKey('bob'), isFalse);

      // Changing only the case of your own name is fine.
      await alice.updateDisplayName('ALICIA');
    },
  );
}
