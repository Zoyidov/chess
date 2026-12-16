import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../online/online_models.dart';
import '../online/online_service.dart';
import 'game_record.dart';

/// Every finished game of the player: games played on this device and, when
/// signed in, the account's online games. Also tracks online games still in
/// progress so screens can offer to continue them.
class GameHistory extends ChangeNotifier {
  GameHistory({OnlineService? online}) : _online = online {
    _online?.addListener(_onAccountChanged);
    _onAccountChanged();
  }

  static const String _prefsKey = 'game_history_v1';

  /// Local games kept on the device.
  static const int maxLocal = 300;

  final OnlineService? _online;
  SharedPreferences? _prefs;

  final List<GameRecord> _local = <GameRecord>[];
  List<GameRecord> _remote = <GameRecord>[];
  List<OnlineGameData> _activeOnline = <OnlineGameData>[];
  String? _uid;
  StreamSubscription<List<OnlineGameData>>? _mySub;
  bool _loadingOnline = false;
  bool _disposed = false;

  /// All finished games, newest first.
  List<GameRecord> get games {
    final List<GameRecord> all = <GameRecord>[..._local, ..._remote]
      ..sort((a, b) => b.playedAt.compareTo(a.playedAt));
    return all;
  }

  /// Online games in progress (or waiting for an answer), newest first.
  List<OnlineGameData> get activeOnline => _activeOnline;

  bool get loadingOnline => _loadingOnline;

  /// The signed-in uid the online part belongs to.
  String? get uid => _uid;

  Future<void> attachStorage(SharedPreferences prefs) async {
    _prefs = prefs;
    final String? raw = prefs.getString(_prefsKey);
    if (raw == null) return;
    try {
      final List<dynamic> list = jsonDecode(raw) as List<dynamic>;
      _local
        ..clear()
        ..addAll(<GameRecord>[
          for (final Object? e in list)
            if (e is Map)
              if (GameRecord.fromJson(e.cast<String, dynamic>())
                  case final GameRecord r)
                r,
        ]);
      _notify();
    } catch (e) {
      debugPrint('Saved games unreadable: $e');
    }
  }

  /// Saves a finished game played on this device.
  void recordLocal(GameRecord record) {
    if (_local.any((r) => r.id == record.id)) return;
    _local.insert(0, record);
    if (_local.length > maxLocal) _local.removeRange(maxLocal, _local.length);
    _prefs?.setString(
      _prefsKey,
      jsonEncode(<Map<String, dynamic>>[for (final r in _local) r.toJson()]),
    );
    _notify();
  }

  /// Clears games stored on this device.
  void clearLocal() {
    _local.clear();
    _prefs?.remove(_prefsKey);
    _notify();
  }

  void _onAccountChanged() {
    final OnlineService? svc = _online;
    final String? uid = svc != null && svc.isAvailable ? svc.user?.uid : null;
    if (uid == _uid) return;
    _uid = uid;
    _mySub?.cancel();
    _mySub = null;
    _remote = <GameRecord>[];
    _activeOnline = <OnlineGameData>[];
    _notify();
    if (uid == null) return;
    _mySub = svc!.watchMyGames().listen((List<OnlineGameData> list) {
      final Set<String> before = <String>{for (final g in _activeOnline) g.id};
      _activeOnline = list.where((g) => !g.isOver).toList()
        ..sort(
          (a, b) => (b.lastMoveAt ?? b.createdAt ?? DateTime(0)).compareTo(
            a.lastMoveAt ?? a.createdAt ?? DateTime(0),
          ),
        );
      final Set<String> now = <String>{for (final g in _activeOnline) g.id};
      // A game left the list: it finished, so fetch the history again.
      if (before.difference(now).isNotEmpty) refreshOnline();
      _notify();
    }, onError: (Object e) => debugPrint('My games stream failed: $e'));
    refreshOnline();
  }

  /// Loads the account's finished online games again.
  Future<void> refreshOnline() async {
    final OnlineService? svc = _online;
    final String? uid = _uid;
    if (svc == null || uid == null) return;
    _loadingOnline = true;
    _notify();
    try {
      final List<OnlineGameData> list = await svc.recentGames(limit: 100);
      if (_disposed || uid != _uid) return;
      _remote = <GameRecord>[
        for (final OnlineGameData g in list)
          if (GameRecord.fromOnline(g, uid) case final GameRecord r) r,
      ];
    } catch (e) {
      debugPrint('Online history failed: $e');
    } finally {
      _loadingOnline = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _online?.removeListener(_onAccountChanged);
    _mySub?.cancel();
    super.dispose();
  }
}

/// Makes the [GameHistory] available to the widget tree.
class GameHistoryScope extends InheritedNotifier<GameHistory> {
  const GameHistoryScope({
    super.key,
    required GameHistory history,
    required super.child,
  }) : super(notifier: history);

  static GameHistory? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GameHistoryScope>()?.notifier;

  /// Falls back to an empty history (tests and previews).
  static GameHistory of(BuildContext context) =>
      maybeOf(context) ?? (_empty ??= GameHistory());

  /// The history to record into, without listening; null outside the app.
  static GameHistory? read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<GameHistoryScope>()?.notifier;

  static GameHistory? _empty;
}

extension GameHistoryContext on BuildContext {
  GameHistory get history => GameHistoryScope.of(this);
}
