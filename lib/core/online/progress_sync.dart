import 'dart:async';

import 'package:flutter/foundation.dart';

import '../state/app_settings.dart';
import 'online_models.dart';
import 'online_service.dart';

/// Keeps lessons, XP and puzzle progress the same on every device the
/// player signs in on. Offline progress is merged in, never lost.
class ProgressSync {
  ProgressSync({
    required this.settings,
    required this.service,
    this.debounce = const Duration(seconds: 2),
    this.recheck = const Duration(seconds: 15),
  }) {
    service.addListener(_onAccount);
    settings.addListener(_onLocalChange);
    _onAccount();
  }

  final AppSettingsController settings;
  final OnlineService service;
  final Duration debounce;

  /// After a sign-in the server may move in progress from an old phone
  /// account, so the stored progress is read once more after this long.
  final Duration recheck;

  String? _syncedUid;
  SyncedProgress? _lastSaved;
  Timer? _timer;
  Timer? _recheckTimer;
  bool _loading = false;

  Future<void> _onAccount() async {
    final String? uid = service.user?.uid;
    if (uid == _syncedUid || _loading) return;
    _timer?.cancel();
    _recheckTimer?.cancel();
    _syncedUid = null;
    _lastSaved = null;
    if (uid == null) return;
    _loading = true;
    try {
      final SyncedProgress? remote = await service.loadProgress();
      if (service.user?.uid != uid) return;
      final SyncedProgress merged = remote == null
          ? settings.progress
          : remote.merge(settings.progress);
      settings.applyProgress(merged);
      SyncedProgress stored = merged;
      if (merged != remote) stored = await service.saveProgress(merged);
      if (service.user?.uid != uid) return;
      if (stored != merged) settings.applyProgress(stored);
      _lastSaved = stored;
      _syncedUid = uid;
      _recheckTimer = Timer(recheck, () => _refresh(uid));
    } catch (e) {
      debugPrint('Progress sync failed: $e');
    } finally {
      _loading = false;
    }
  }

  /// Takes in whatever was stored for [uid] since the last read.
  Future<void> _refresh(String uid) async {
    if (_syncedUid != uid || service.user?.uid != uid) return;
    try {
      final SyncedProgress? remote = await service.loadProgress();
      if (remote == null || _syncedUid != uid) return;
      final SyncedProgress merged = remote.merge(settings.progress);
      if (merged == settings.progress) return;
      _lastSaved = remote == merged ? merged : _lastSaved;
      settings.applyProgress(merged);
    } catch (e) {
      debugPrint('Progress refresh failed: $e');
    }
  }

  void _onLocalChange() {
    if (_syncedUid == null || _syncedUid != service.user?.uid) return;
    if (settings.progress == _lastSaved) return;
    _timer?.cancel();
    _timer = Timer(debounce, _flush);
  }

  Future<void> _flush() async {
    final SyncedProgress p = settings.progress;
    if (_syncedUid == null || p == _lastSaved) return;
    try {
      final SyncedProgress stored = await service.saveProgress(p);
      _lastSaved = stored;
      if (stored != p && _syncedUid == service.user?.uid) {
        settings.applyProgress(stored);
      }
    } catch (e) {
      debugPrint('Progress save failed: $e');
    }
  }

  void dispose() {
    _timer?.cancel();
    _recheckTimer?.cancel();
    service.removeListener(_onAccount);
    settings.removeListener(_onLocalChange);
  }
}
