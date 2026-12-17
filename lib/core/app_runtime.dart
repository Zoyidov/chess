import 'package:flutter/widgets.dart';

import 'notifications/push_notifications.dart';
import 'update/app_update.dart';

/// App-wide objects that live outside the widget tree.
abstract final class AppRuntime {
  /// Navigator of the whole app, for opening screens from notifications.
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  /// Null when push notifications are not set up on this platform.
  static PushNotifications? push;

  /// Null when update checks are not set up.
  static AppUpdateService? updates;

  static String? _visibleGameId;

  /// The online game on screen, so its own notifications are skipped.
  static String? get visibleGameId => _visibleGameId;
  static set visibleGameId(String? id) {
    _visibleGameId = id;
    push?.visibleGameId = id;
  }

  /// Invites already shown or opened, so each one pops up once.
  static final Set<String> seenInvites = <String>{};
}
