import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/widgets/chess_artwork.dart';
import 'core/app_runtime.dart';
import 'core/feedback/game_feedback.dart';
import 'core/notifications/push_notifications.dart';
import 'core/online/deep_links.dart';
import 'core/online/device_id.dart';
import 'core/online/firebase_online_service.dart';
import 'core/online/online_service.dart';
import 'core/online/progress_sync.dart';
import 'core/state/app_settings.dart';
import 'core/stats/game_history.dart';
import 'core/theme/app_theme.dart';
import 'core/update/app_update.dart';
import 'core/update/update_dialog.dart';
import 'features/online/account_watcher.dart';
import 'features/online/friends_screen.dart';
import 'features/online/online_lobby_screen.dart';
import 'features/online/online_match_screen.dart';
import 'features/online/play_friend_screen.dart';
import 'features/onboarding/splash_screen.dart';
import 'features/shell/main_shell.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  GameFeedback.player = AssetSoundPlayer();
  LicenseRegistry.addLicense(_pieceSetLicenses);
  final AppSettingsController settings = AppSettingsController();
  SharedPreferences? prefs;
  try {
    prefs = await SharedPreferences.getInstance();
    settings.attachStorage(prefs);
  } catch (e) {
    debugPrint('Settings storage unavailable: $e');
  }
  // Decode the chosen piece set early, for the small boards on the home page.
  final String? pieceFolder = settings.pieceSet.folder;
  if (pieceFolder != null) PieceSetImages.of(pieceFolder);

  OnlineService online = OfflineOnlineService();
  bool firebaseReady = false;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    online = FirebaseOnlineService(deviceId: loadDeviceId(prefs));
    firebaseReady = true;
  } catch (e) {
    // No Firebase for this platform (Linux) or no config: play offline.
    debugPrint('Firebase unavailable, playing offline: $e');
  }

  if (firebaseReady && PushNotifications.supported) {
    FirebaseMessaging.onBackgroundMessage(firebaseBackgroundMessageHandler);
    AppRuntime.push = PushNotifications(
      service: online,
      onOpen: openPushTarget,
      localeCode: () => settings.locale.code,
    );
  }
  if (firebaseReady && AppUpdateService.supported) {
    AppRuntime.updates = AppUpdateService();
  }

  final GameHistory history = GameHistory(online: online);
  if (prefs != null) await history.attachStorage(prefs);

  runApp(
    StrategicChessApp(controller: settings, online: online, history: history),
  );
}

/// Opens the screen a tapped notification is about.
void openPushTarget(PushTarget target) {
  final NavigatorState? nav = AppRuntime.navigatorKey.currentState;
  if (nav == null) return;
  final Widget screen;
  switch (target.type) {
    case PushType.turn:
    case PushType.gameOver:
    case PushType.invite:
      final String? id = target.gameId;
      // The match screen has its own Accept and Decline: no pop-up as well.
      if (id != null) AppRuntime.seenInvites.add(id);
      screen = id == null || id.isEmpty
          ? const OnlineLobbyScreen()
          : OnlineMatchScreen(gameId: id);
    case PushType.friendRequest:
    case PushType.friendAccepted:
      screen = const FriendsScreen();
    case PushType.other:
      return;
  }
  nav.push(MaterialPageRoute<void>(builder: (_) => screen));
}

/// Opens a game or player link: the code goes into "Play a friend",
/// which joins the game or follows the player.
void openDeepLink(String code) {
  final NavigatorState? nav = AppRuntime.navigatorKey.currentState;
  if (nav == null) return;
  nav.push(
    MaterialPageRoute<void>(builder: (_) => PlayFriendScreen(joinCode: code)),
  );
}

class StrategicChessApp extends StatefulWidget {
  const StrategicChessApp({
    super.key,
    this.controller,
    this.online,
    this.history,
  });

  final AppSettingsController? controller;

  /// Defaults to offline play (tests, platforms without Firebase).
  final OnlineService? online;

  /// Finished games; defaults to an in-memory history.
  final GameHistory? history;

  @override
  State<StrategicChessApp> createState() => _StrategicChessAppState();
}

class _StrategicChessAppState extends State<StrategicChessApp> {
  late final AppSettingsController _controller =
      widget.controller ?? AppSettingsController();
  late final bool _ownsController = widget.controller == null;
  late final OnlineService _online = widget.online ?? OfflineOnlineService();
  late final GameHistory _history =
      widget.history ?? GameHistory(online: _online);
  late final bool _ownsHistory = widget.history == null;
  ProgressSync? _sync;
  bool _updateChecked = false;
  late final bool _startInShell = _controller.onboarded || _online.isSignedIn;
  final DeepLinkObserver _links = DeepLinkObserver(openDeepLink);

  @override
  void initState() {
    super.initState();
    // Before the app's own navigator, so links never reach it as routes.
    WidgetsBinding.instance.addObserver(_links);
    if (_online.isAvailable) {
      _sync = ProgressSync(settings: _controller, service: _online);
    }
    final PushNotifications? push = AppRuntime.push;
    if (push != null) {
      unawaited(push.start(enabled: _controller.notificationsEnabled));
      _controller.addListener(() => push.localeChanged());
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkUpdate());
  }

  Future<void> _checkUpdate() async {
    final AppUpdateService? updates = AppRuntime.updates;
    if (updates == null || _updateChecked) return;
    _updateChecked = true;
    final UpdateInfo? info = await updates.check(_controller.locale.code);
    if (info == null || info.kind == UpdateKind.none) return;
    final BuildContext? ctx = AppRuntime.navigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) return;
    await showUpdateDialog(ctx, info, updates);
  }

  Route<void> _homeRoute() => MaterialPageRoute<void>(
    settings: const RouteSettings(name: Navigator.defaultRouteName),
    builder: (_) => _startInShell ? const MainShell() : const SplashScreen(),
  );

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(_links);
    _sync?.dispose();
    if (_ownsHistory) _history.dispose();
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return OnlineScope(
      service: _online,
      child: AppSettingsScope(
        controller: _controller,
        child: GameHistoryScope(
          history: _history,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return MaterialApp(
                navigatorKey: AppRuntime.navigatorKey,
                title: 'JS Chess',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light(),
                darkTheme: AppTheme.dark(),
                themeMode: _controller.themeMode,
                locale: _controller.locale.toLocale(),
                supportedLocales: const <Locale>[
                  Locale('uz'),
                  Locale('ru'),
                  Locale('en'),
                ],
                localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                builder: (context, child) =>
                    AccountWatcher(child: child ?? const SizedBox.shrink()),
                onGenerateRoute: (RouteSettings r) =>
                    r.name == Navigator.defaultRouteName ? _homeRoute() : null,
                // A link that started the app opens over the home screen.
                onGenerateInitialRoutes: (String initial) {
                  final String? code = _startInShell
                      ? DeepLinks.codeIn(initial)
                      : null;
                  return <Route<dynamic>>[
                    _homeRoute(),
                    if (code != null)
                      MaterialPageRoute<void>(
                        builder: (_) => PlayFriendScreen(joinCode: code),
                      ),
                  ];
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The licenses of the piece pictures (assets/pieces/LICENSES.md), so they
/// show in the app's list of licenses.
Stream<LicenseEntry> _pieceSetLicenses() async* {
  final String mit = await rootBundle.loadString(
    'assets/pieces/MIT_LICENSE.txt',
  );
  final String apache = await rootBundle.loadString(
    'assets/pieces/APACHE_LICENSE.txt',
  );
  final String bsd = await rootBundle.loadString(
    'assets/pieces/BSD_LICENSE.txt',
  );
  yield LicenseEntryWithLineBreaks(<String>[
    'Standard chess pieces (Colin M.L. Burnett)',
  ], bsd);
  yield LicenseEntryWithLineBreaks(<String>[
    'Fantasy, Spatial, Celtic chess pieces',
  ], mit);
  yield LicenseEntryWithLineBreaks(<String>['Chessnut chess pieces'], apache);
  yield const LicenseEntryWithLineBreaks(<String>[
    'RhosGFX pixel chess pieces',
  ], 'CC0 1.0 Universal (public domain dedication), by RhosGFX.');
}
