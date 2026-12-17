import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../chess/chess_game.dart';

enum GameSound { move, capture, check, lowTime, tick, checkmate, gameOver }

/// Plays the files in assets/sounds.
abstract interface class SoundPlayer {
  void play(GameSound sound);
}

/// Sound files through the phone's speaker. Other apps' music keeps playing,
/// and the silent switch is respected.
class AssetSoundPlayer implements SoundPlayer {
  static const Map<GameSound, String> _files = <GameSound, String>{
    GameSound.move: 'move',
    GameSound.capture: 'capture',
    GameSound.check: 'check',
    GameSound.lowTime: 'low_time',
    GameSound.tick: 'tick',
    GameSound.checkmate: 'checkmate',
    GameSound.gameOver: 'game_over',
  };

  /// Ambient on iOS does both by itself; on Android the game asks for no
  /// audio focus.
  @visibleForTesting
  static final AudioContext audioContext = AudioContext(
    iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
    android: const AudioContextAndroid(
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.none,
    ),
  );

  final Map<GameSound, Future<AudioPlayer>> _players =
      <GameSound, Future<AudioPlayer>>{};

  Future<AudioPlayer> _load(GameSound sound) async {
    final AudioPlayer p = AudioPlayer();
    await p.setAudioContext(audioContext);
    await p.setReleaseMode(ReleaseMode.stop);
    await p.setSource(AssetSource('sounds/${_files[sound]}.wav'));
    return p;
  }

  @override
  void play(GameSound sound) => unawaited(_play(sound));

  Future<void> _play(GameSound sound) async {
    try {
      final AudioPlayer p = await (_players[sound] ??= _load(sound));
      await p.stop();
      await p.resume();
    } catch (e) {
      unawaited(_players.remove(sound));
      debugPrint('Sound failed: $e');
    }
  }
}

/// Turns what happens in one live game into sound and vibration: moves,
/// captures, checks, a clock running low and the end of the game.
class GameFeedback {
  GameFeedback({required this.soundOn, required this.vibrationOn});

  /// Set at startup. Null (tests, no audio) plays nothing.
  static SoundPlayer? player;

  /// The clock is low from here: one warning, then a tick every second for
  /// the last [countdown].
  static const Duration lowTime = Duration(seconds: 30);
  static const Duration countdown = Duration(seconds: 10);

  final bool Function() soundOn;
  final bool Function() vibrationOn;

  int? _ply;
  bool _wasOver = false;
  final Set<PieceSide> _warned = <PieceSide>{};
  int? _lastSecond;

  void _sound(GameSound s) {
    if (soundOn()) player?.play(s);
  }

  void _vibrate(
    Future<void> Function() impact, {
    List<int> again = const <int>[],
  }) {
    if (!vibrationOn()) return;
    unawaited(impact());
    for (final int ms in again) {
      Timer(Duration(milliseconds: ms), () => unawaited(impact()));
    }
  }

  /// Call after every change of the game. The first call only notes where
  /// the game stands, so opening a game makes no noise.
  void onGame(ChessGame game, {required GameResult? result}) {
    final int ply = game.moves.length;
    final int? before = _ply;
    final bool ended = result != null && !_wasOver;
    _ply = ply;
    _wasOver = result != null;
    if (before == null) return;
    if (ended) {
      if (result.reason == GameEndReason.checkmate) {
        _sound(GameSound.checkmate);
        // Lands with the falling king.
        _vibrate(HapticFeedback.heavyImpact, again: const [450, 620, 740]);
      } else {
        _sound(GameSound.gameOver);
        _vibrate(HapticFeedback.heavyImpact, again: const [180]);
      }
      return;
    }
    if (ply <= before) {
      if (ply < before) _warned.clear();
      return;
    }
    if (game.position.isInCheck()) {
      _sound(GameSound.check);
      _vibrate(HapticFeedback.heavyImpact, again: const [120]);
    } else if (game.lastMove?.move.isCapture ?? false) {
      _sound(GameSound.capture);
      _vibrate(HapticFeedback.mediumImpact);
    } else {
      _sound(GameSound.move);
      _vibrate(HapticFeedback.lightImpact);
    }
  }

  /// Call while the clock of a player on this device runs.
  void onClock(PieceSide side, Duration left) {
    if (left > lowTime) {
      // Increments can lift the clock out of danger again.
      _warned.remove(side);
      return;
    }
    if (left <= Duration.zero) return;
    if (_warned.add(side)) {
      _sound(GameSound.lowTime);
      _vibrate(HapticFeedback.heavyImpact, again: const [180, 360]);
      _lastSecond = null;
      return;
    }
    if (left > countdown) return;
    final int second = (left.inMilliseconds / 1000).ceil();
    if (second == _lastSecond) return;
    _lastSecond = second;
    _sound(GameSound.tick);
    _vibrate(HapticFeedback.selectionClick);
  }

  /// A move set in advance.
  void onPremove() => _vibrate(HapticFeedback.selectionClick);
}
