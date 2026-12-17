import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

const String _key = 'device_id';

/// A random id for this installation, kept in [prefs]. An account is signed
/// in on one device at a time, and this tells the devices apart.
String loadDeviceId(SharedPreferences? prefs) {
  final String? saved = prefs?.getString(_key);
  if (saved != null && saved.isNotEmpty) return saved;
  final String id = newDeviceId();
  prefs?.setString(_key, id);
  return id;
}

String newDeviceId() {
  final Random r = Random.secure();
  const String chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
  return List<String>.generate(
    20,
    (_) => chars[r.nextInt(chars.length)],
  ).join();
}
