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
  }) {
    service.addListener(_onAccount);
    settings.addListener(_onLocalChange);
    _onAccount();
  }

  final AppSettingsController settings;
  final OnlineService service;
  final Duration debounce;

  String? _syncedUid;
  SyncedProgress? _lastSaved;
  Timer? _timer;
  bool _loading = false;

  Future<void> _onAccount() async {
    final String? uid = service.user?.uid;
    if (uid == _syncedUid || _loading) return;
    _timer?.cancel();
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
      if (merged != remote) await service.saveProgress(merged);
      _lastSaved = merged;
      _syncedUid = uid;
    } catch (e) {
      debugPrint('Progress sync failed: $e');
    } finally {
      _loading = false;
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
      await service.saveProgress(p);
      _lastSaved = p;
    } catch (e) {
      debugPrint('Progress save failed: $e');
    }
  }

  void dispose() {
    _timer?.cancel();
    service.removeListener(_onAccount);
    settings.removeListener(_onLocalChange);
  }
}
