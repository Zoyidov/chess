import 'package:flutter/widgets.dart';

import 'online_game_logic.dart';

/// Links that open the app: `https://chess-2157e.web.app/join/ABCD` for a
/// game a friend made, `/u/ABC123` for a player's friend code. The web page
/// at that address (hosting/index.html) sends the phone on to
/// `jschess://open/join/ABCD`, which the app registers on Android and iOS.
abstract final class DeepLinks {
  static const String site = 'https://chess-2157e.web.app';

  static String game(String roomCode) => '$site/join/$roomCode';
  static String player(String friendCode) => '$site/u/$friendCode';

  /// The code in a link or route such as `/join/ABCD`,
  /// `jschess://open/u/ABC123` or the https address. Null for anything else.
  static String? codeIn(String? location) {
    if (location == null || location.isEmpty) return null;
    final Uri? uri = Uri.tryParse(location);
    if (uri == null) return null;
    final List<String> parts = uri.pathSegments
        .where((s) => s.isNotEmpty)
        .toList();
    if (parts.length != 2) return null;
    final String code = normalizeRoomCode(parts[1]);
    return switch (parts[0]) {
      'join' when code.length == kRoomCodeLength => code,
      'u' when code.length == kFriendCodeLength => code,
      _ => null,
    };
  }
}

/// Takes the links the system hands a running app before the navigator
/// sees them, because the app has no named routes. [onCode] opens the
/// code; any other route is ignored rather than shown as an error.
class DeepLinkObserver with WidgetsBindingObserver {
  DeepLinkObserver(this.onCode);

  final void Function(String code) onCode;

  @override
  Future<bool> didPushRouteInformation(RouteInformation info) async {
    final String? code = DeepLinks.codeIn(info.uri.toString());
    if (code != null) onCode(code);
    return info.uri.path.isNotEmpty && info.uri.path != '/';
  }

  @override
  Future<bool> didPushRoute(String route) async {
    final String? code = DeepLinks.codeIn(route);
    if (code != null) onCode(code);
    return route.isNotEmpty && route != '/';
  }
}
