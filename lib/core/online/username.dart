/// One account per name, case ignored: `usernames/{key}` names its owner.

/// The key a name is reserved under, or null when it can't be one: empty,
/// too long, or holding a character a document id can't have.
String? usernameKey(String name) {
  final String n = name.trim();
  if (n.isEmpty || n.length > 24) return null;
  final String key = n.toLowerCase();
  if (key.contains('/') || key == '.' || key == '..') return null;
  if (key.startsWith('__') && key.endsWith('__')) return null;
  return key;
}

/// Names to try for an account whose name is taken: `Ali`, `Ali 2`, …
Iterable<String> nameCandidates(String name, {int count = 20}) sync* {
  yield name;
  for (int i = 2; i <= count; i++) {
    final String suffix = ' $i';
    final int room = 24 - suffix.length;
    yield (name.length > room ? name.substring(0, room) : name).trimRight() +
        suffix;
  }
}
