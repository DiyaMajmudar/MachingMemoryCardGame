import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../services/storage_service.dart';

class SoundManager {
  static late AudioPlayer _flip;
  static late AudioPlayer _match;
  static late AudioPlayer _wrong;
  static late AudioPlayer _win;
  static late AudioPlayer _music;

  static bool _ready = false;
  static bool _starting = false;
  static bool _pausedByApp = false;

  static Future<void> init() async {
    try {
      // Let sound effects play on top of the background music.
      await AudioPlayer.global.setAudioContext(
        AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build(),
      );

      _flip = AudioPlayer();
      _match = AudioPlayer();
      _wrong = AudioPlayer();
      _win = AudioPlayer();
      _music = AudioPlayer();

      for (final p in [_flip, _match, _wrong, _win]) {
        await p.setPlayerMode(PlayerMode.lowLatency);
        await p.setReleaseMode(ReleaseMode.stop);
      }

      await _music.setReleaseMode(ReleaseMode.loop);
      await _music.setVolume(StorageService.getMusicVolume());
      _ready = true;
    } catch (e) {
      debugPrint('SoundManager init failed: $e');
      _ready = false;
    }
  }

  // ---------------- Sound effects ----------------

  static Future<void> _play(AudioPlayer player, String file) async {
    if (!_ready || !StorageService.getSound()) return;
    try {
      await player.stop();
      await player.setVolume(StorageService.getSfxVolume());
      await player.play(AssetSource('sounds/$file'));
    } catch (e) {
      debugPrint('Sound effect "$file" failed: $e');
    }
  }

  static void playFlip() => _play(_flip, 'flip.mp3');
  static void playMatch() => _play(_match, 'match.mp3');
  static void playWrong() => _play(_wrong, 'wrong.mp3');
  static void playWin() => _play(_win, 'win.mp3');

  // ---------------- Background music ----------------

  /// Starts (or resumes) the music if it is switched on and not playing.
  /// Safe to call as often as you like: it does nothing if already playing.
  /// It is called from the splash screen AND on every tap, because browsers
  /// and some phones block music until the user has touched the screen.
  static Future<void> startMusic() async {
    if (!_ready || _starting) return;
    if (!StorageService.getMusic()) return;
    if (_music.state == PlayerState.playing) return;

    _starting = true;
    try {
      await _music.setVolume(StorageService.getMusicVolume());
      if (_music.state == PlayerState.paused) {
        await _music.resume();
      } else {
        await _music.play(AssetSource('sounds/background.mp3'));
      }
      _pausedByApp = false;
    } catch (e) {
      // Usually "blocked until first tap". The next tap tries again.
      debugPrint('Music could not start yet: $e');
    } finally {
      _starting = false;
    }
  }

  static Future<void> stopMusic() async {
    if (!_ready) return;
    try {
      await _music.pause();
    } catch (e) {
      debugPrint('Music pause failed: $e');
    }
    _pausedByApp = false;
  }

  /// Call after the Music switch changes in Settings.
  static Future<void> updateMusic() async {
    if (StorageService.getMusic()) {
      await startMusic();
    } else {
      await stopMusic();
    }
  }

  /// Live volume change while dragging the slider (saved separately).
  static Future<void> setMusicVolume(double value) async {
    if (!_ready) return;
    try {
      await _music.setVolume(value);
    } catch (e) {
      debugPrint('Music volume failed: $e');
    }
  }

  /// Pause the music when the app goes to the background.
  static Future<void> onAppPaused() async {
    if (!_ready || _music.state != PlayerState.playing) return;
    try {
      await _music.pause();
      _pausedByApp = true;
    } catch (e) {
      debugPrint('Music pause failed: $e');
    }
  }

  /// Resume the music when the app comes back.
  static Future<void> onAppResumed() async {
    if (!_ready || !_pausedByApp) return;
    _pausedByApp = false;
    await startMusic();
  }
}