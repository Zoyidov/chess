import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../online/online_service.dart';

/// What a notification is about. Sent by the Cloud Functions in
/// `functions/src/index.ts` in the message's `data.type`.
enum PushType { invite, turn, gameOver, friendRequest, friendAccepted, other }

class PushTarget {
  const PushTarget(this.type, {this.gameId});

  factory PushTarget.fromData(Map<String, dynamic> data) => PushTarget(
    PushType.values.firstWhere(
      (t) => t.name == data['type'],
      orElse: () => PushType.other,
    ),
    gameId: data['gameId'] as String?,
  );

  final PushType type;
  final String? gameId;

  String get payload => '${type.name}|${gameId ?? ''}';

  static PushTarget? fromPayload(String? p) {
    if (p == null || !p.contains('|')) return null;
    final List<String> parts = p.split('|');
    return PushTarget.fromData(<String, dynamic>{
      'type': parts[0],
      'gameId': parts[1].isEmpty ? null : parts[1],
    });
  }
}

/// Runs when a push arrives while the app is closed. Android and iOS show
/// it themselves, so there is nothing to do here.
@pragma('vm:entry-point')
Future<void> firebaseBackgroundMessageHandler(RemoteMessage message) async {}

/// Push notifications: permission, the device token on the account,
/// banners while the app is open, and opening the right screen on tap.
class PushNotifications {
  PushNotifications({
    required this.service,
    required this.onOpen,
    this.localeCode = _defaultLocale,
  });

  static String _defaultLocale() => 'uz';

  final OnlineService service;

  /// Language of the notifications this device gets (uz, ru or en).
  final String Function() localeCode;

  /// Opens the screen for a tapped notification.
  final void Function(PushTarget target) onOpen;

  /// The game on screen; its own "your move" banners are not shown.
  String? visibleGameId;

  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();
  final List<StreamSubscription<Object?>> _subs = [];
  String? _token;
  String? _tokenOwner;
  bool _enabled = true;

  static const AndroidNotificationChannel _games = AndroidNotificationChannel(
    'games',
    'Games',
    description: 'Challenges, your move and game results',
    importance: Importance.high,
  );
  static const AndroidNotificationChannel _social = AndroidNotificationChannel(
    'social',
    'Friends',
    description: 'Friend requests',
    importance: Importance.defaultImportance,
  );

  static bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> start({required bool enabled}) async {
    _enabled = enabled;
    if (!supported) return;
    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@drawable/ic_notification'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (r) {
        final PushTarget? t = PushTarget.fromPayload(r.payload);
        if (t != null) onOpen(t);
      },
    );
    final AndroidFlutterLocalNotificationsPlugin? android = _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.createNotificationChannel(_games);
    await android?.createNotificationChannel(_social);

    final FirebaseMessaging m = FirebaseMessaging.instance;
    // iOS: show banners for pushes that arrive while the app is open
    // only through our own local notification, to skip the current game.
    await m.setForegroundNotificationPresentationOptions(
      alert: false,
      badge: true,
      sound: false,
    );
    _subs.add(FirebaseMessaging.onMessage.listen(_onForeground));
    _subs.add(
      FirebaseMessaging.onMessageOpenedApp.listen(
        (msg) => onOpen(PushTarget.fromData(msg.data)),
      ),
    );
    _subs.add(m.onTokenRefresh.listen((t) => _register(t)));
    final RemoteMessage? first = await m.getInitialMessage();
    if (first != null) {
      // Let the first screen build before opening the game.
      Future<void>.delayed(
        const Duration(milliseconds: 600),
        () => onOpen(PushTarget.fromData(first.data)),
      );
    }
    service.addListener(_onAccount);
    await _onAccount();
  }

  /// Turns notifications on or off for this device.
  Future<void> setEnabled(bool enabled) async {
    _enabled = enabled;
    if (!supported) return;
    if (enabled) {
      await _onAccount(askPermission: true);
    } else {
      await _unregister();
    }
  }

  Future<void> _onAccount({bool askPermission = false}) async {
    final String? uid = service.user?.uid;
    if (uid == _tokenOwner && !askPermission) return;
    if (uid == null || !_enabled) {
      await _unregister();
      return;
    }
    try {
      final NotificationSettings s = await FirebaseMessaging.instance
          .requestPermission();
      if (s.authorizationStatus == AuthorizationStatus.denied) return;
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        // The APNs token comes a moment after permission is granted.
        for (
          int i = 0;
          i < 10 && await FirebaseMessaging.instance.getAPNSToken() == null;
          i++
        ) {
          await Future<void>.delayed(const Duration(milliseconds: 500));
        }
      }
      final String? token = await FirebaseMessaging.instance.getToken();
      if (token != null) await _register(token);
    } catch (e) {
      debugPrint('Push setup failed: $e');
    }
  }

  Future<void> _register(String token) async {
    if (!_enabled || service.user == null) return;
    if (_token != null && _token != token) {
      await service.removeDeviceToken(_token!);
    }
    _token = token;
    _tokenOwner = service.user!.uid;
    _savedLocale = localeCode();
    await service.saveDeviceToken(token, locale: _savedLocale);
  }

  String? _savedLocale;

  /// Call when the app language changes, so notifications follow it.
  Future<void> localeChanged() async {
    final String? t = _token;
    if (t != null && _savedLocale != localeCode()) await _register(t);
  }

  Future<void> _unregister() async {
    final String? t = _token;
    _token = null;
    _tokenOwner = null;
    if (t != null) await service.removeDeviceToken(t);
  }

  /// Call before signing out, so this phone stops getting the old
  /// account's notifications.
  Future<void> beforeSignOut() => _unregister();

  Future<void> _onForeground(RemoteMessage msg) async {
    final PushTarget t = PushTarget.fromData(msg.data);
    if (t.gameId != null &&
        t.gameId == visibleGameId &&
        (t.type == PushType.turn || t.type == PushType.gameOver)) {
      return;
    }
    // With the app open, the invite pops up on screen with Accept and
    // Decline, so a banner on top would only say it twice.
    if (t.type == PushType.invite) return;
    final RemoteNotification? n = msg.notification;
    if (n == null) return;
    final bool social =
        t.type == PushType.friendRequest || t.type == PushType.friendAccepted;
    await _local.show(
      id:
          (msg.messageId?.hashCode ?? DateTime.now().millisecondsSinceEpoch) &
          0x7fffffff,
      title: n.title,
      body: n.body,
      payload: t.payload,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          social ? _social.id : _games.id,
          social ? _social.name : _games.name,
          channelDescription: social ? _social.description : _games.description,
          importance: social ? Importance.defaultImportance : Importance.high,
          priority: social ? Priority.defaultPriority : Priority.high,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
        ),
      ),
    );
  }

  void dispose() {
    service.removeListener(_onAccount);
    for (final StreamSubscription<Object?> s in _subs) {
      s.cancel();
    }
  }
}
