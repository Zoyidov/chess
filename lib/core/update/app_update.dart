import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Compares dotted versions: `1.2.10` > `1.2.9`. Build suffixes
/// (`+5`) and text (`-beta`) are ignored.
int compareVersions(String a, String b) {
  List<int> parts(String v) => v
      .split('+')
      .first
      .split('-')
      .first
      .split('.')
      .map((p) => int.tryParse(p.trim()) ?? 0)
      .toList();
  final List<int> x = parts(a);
  final List<int> y = parts(b);
  for (int i = 0; i < 3; i++) {
    final int d = (i < x.length ? x[i] : 0) - (i < y.length ? y[i] : 0);
    if (d != 0) return d.sign;
  }
  return 0;
}

enum UpdateKind { none, optional, required }

/// What Remote Config says about updates (see remoteconfig.template.json).
class UpdateInfo {
  const UpdateInfo({
    required this.kind,
    required this.currentVersion,
    required this.latestVersion,
    this.message = '',
    this.storeUrl = '',
  });

  final UpdateKind kind;
  final String currentVersion;
  final String latestVersion;

  /// Release notes in the player's language; may be empty.
  final String message;
  final String storeUrl;

  /// Decides from the parameters alone (used by tests).
  static UpdateKind decide({
    required String current,
    required String minVersion,
    required String latestVersion,
  }) {
    if (minVersion.isNotEmpty && compareVersions(current, minVersion) < 0) {
      return UpdateKind.required;
    }
    if (latestVersion.isNotEmpty &&
        compareVersions(current, latestVersion) < 0) {
      return UpdateKind.optional;
    }
    return UpdateKind.none;
  }
}

/// Checks Remote Config for a newer version and opens the store.
class AppUpdateService {
  static const Map<String, dynamic> defaults = <String, dynamic>{
    'min_version': '',
    'latest_version': '',
    'update_message_uz': '',
    'update_message_ru': '',
    'update_message_en': '',
    'android_store_url': '',
    'ios_store_url': '',
  };

  static bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Returns null when nothing could be checked (no network, web, ...).
  Future<UpdateInfo?> check(String languageCode) async {
    if (!supported) return null;
    try {
      final FirebaseRemoteConfig rc = FirebaseRemoteConfig.instance;
      await rc.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: kDebugMode
              ? const Duration(minutes: 1)
              : const Duration(hours: 1),
        ),
      );
      await rc.setDefaults(defaults);
      await rc.fetchAndActivate();
      final PackageInfo info = await PackageInfo.fromPlatform();
      final bool ios = defaultTargetPlatform == TargetPlatform.iOS;
      final String latest = rc.getString('latest_version').trim();
      final String min = rc.getString('min_version').trim();
      String message = rc.getString('update_message_$languageCode').trim();
      if (message.isEmpty) message = rc.getString('update_message_en').trim();
      return UpdateInfo(
        kind: UpdateInfo.decide(
          current: info.version,
          minVersion: min,
          latestVersion: latest,
        ),
        currentVersion: info.version,
        latestVersion: latest.isEmpty ? min : latest,
        message: message,
        storeUrl: rc
            .getString(ios ? 'ios_store_url' : 'android_store_url')
            .trim(),
      );
    } catch (e) {
      debugPrint('Update check failed: $e');
      return null;
    }
  }

  /// On Android, uses Google Play's own update screen when Play offers
  /// one; otherwise opens the store page.
  Future<void> startUpdate(UpdateInfo info) async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      try {
        final AppUpdateInfo play = await InAppUpdate.checkForUpdate();
        if (play.updateAvailability == UpdateAvailability.updateAvailable &&
            play.immediateUpdateAllowed) {
          await InAppUpdate.performImmediateUpdate();
          return;
        }
      } catch (e) {
        // Not installed from Google Play (debug builds, other stores).
        debugPrint('Play in-app update unavailable: $e');
      }
    }
    final Uri? uri = Uri.tryParse(info.storeUrl);
    if (uri != null && uri.hasScheme) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
