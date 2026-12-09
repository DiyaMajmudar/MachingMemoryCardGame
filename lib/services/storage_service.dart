import 'package:shared_preferences/shared_preferences.dart';

import '../models/game_record.dart';
import '../utils/constants.dart';

class StorageService {
  static late SharedPreferences _prefs;

  static const List<String> _levels = ['easy', 'medium', 'hard'];
  static const int historyLimit = 10;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ---------- Player ----------
  static String getPlayerName() => _prefs.getString('playerName') ?? '';
  static Future<void> setPlayerName(String value) =>
      _prefs.setString('playerName', value);
  static bool hasPlayerName() {
    final name = _prefs.getString('playerName');
    return name != null && name.trim().isNotEmpty;
  }

  /// Index into AppColors.avatarColors.
  static int getAvatarIndex() => _prefs.getInt('avatarIndex') ?? 0;
  static Future<void> setAvatarIndex(int value) =>
      _prefs.setInt('avatarIndex', value);

  // ---------- Settings ----------
  static String getDifficulty() => _prefs.getString('difficulty') ?? 'easy';
  static Future<void> setDifficulty(String value) =>
      _prefs.setString('difficulty', value);

  static String getTheme() => _prefs.getString('theme') ?? '😀 Emojis';
  static Future<void> setTheme(String value) => _prefs.setString('theme', value);

  static bool getSound() => _prefs.getBool('sound') ?? true;
  static Future<void> setSound(bool value) => _prefs.setBool('sound', value);

  static bool getMusic() => _prefs.getBool('music') ?? true;
  static Future<void> setMusic(bool value) => _prefs.setBool('music', value);

  static bool getDarkMode() => _prefs.getBool('darkMode') ?? false;
  static Future<void> setDarkMode(bool value) =>
      _prefs.setBool('darkMode', value);

  // ---------- Volume ----------
  static double getMusicVolume() => _prefs.getDouble('musicVolume') ?? 0.6;
  static Future<void> setMusicVolume(double value) =>
      _prefs.setDouble('musicVolume', value);

  static double getSfxVolume() => _prefs.getDouble('sfxVolume') ?? 1.0;
  static Future<void> setSfxVolume(double value) =>
      _prefs.setDouble('sfxVolume', value);

  // ---------- Last game result ----------
  static int getScore() => _prefs.getInt('score') ?? 0;
  static Future<void> setScore(int value) => _prefs.setInt('score', value);

  static int getMoves() => _prefs.getInt('moves') ?? 0;
  static Future<void> setMoves(int value) => _prefs.setInt('moves', value);

  static String getTime() => _prefs.getString('time') ?? '00:00';
  static Future<void> setTime(String value) => _prefs.setString('time', value);

  static int getPairs() => _prefs.getInt('pairs') ?? 0;
  static Future<void> setPairs(int value) => _prefs.setInt('pairs', value);

  static Future<void> clearResult() async {
    await _prefs.remove('score');
    await _prefs.remove('moves');
    await _prefs.remove('time');
    await _prefs.remove('pairs');
  }

  // ---------- Overall statistics ----------
  static int getGames() => _prefs.getInt('games') ?? 0;
  static Future<void> setGames(int value) => _prefs.setInt('games', value);

  static int getWins() => _prefs.getInt('wins') ?? 0;
  static Future<void> setWins(int value) => _prefs.setInt('wins', value);

  static int getHighScore() => _prefs.getInt('highScore') ?? 0;
  static Future<void> setHighScore(int value) =>
      _prefs.setInt('highScore', value);

  static String getBestTime() => _prefs.getString('bestTime') ?? '00:00';
  static bool hasBestTime() => _prefs.containsKey('bestTime');
  static Future<void> setBestTime(String value) =>
      _prefs.setString('bestTime', value);

  static Future<void> incrementGames() async {
    await setGames(getGames() + 1);
  }

  static Future<void> incrementGamesAndWins() async {
    await setGames(getGames() + 1);
    await setWins(getWins() + 1);
  }

  // ---------- Per-level statistics ----------
  static int getLevelGames(String level) => _prefs.getInt('games_$level') ?? 0;
  static int getLevelWins(String level) => _prefs.getInt('wins_$level') ?? 0;
  static int getLevelBestScore(String level) =>
      _prefs.getInt('best_score_$level') ?? 0;

  /// Best time in seconds for this level, or null if never won.
  static int? getLevelBestSeconds(String level) =>
      _prefs.getInt('best_time_$level');

  // ---------- Recording games ----------

  /// Call once when a game is won. Updates overall stats, per-level stats,
  /// the last result (for the result page) and the recent games list.
  static Future<void> recordWin({
    required String level,
    required String theme,
    required int score,
    required int moves,
    required int seconds,
  }) async {
    // Per level
    await _prefs.setInt('games_$level', getLevelGames(level) + 1);
    await _prefs.setInt('wins_$level', getLevelWins(level) + 1);
    if (score > getLevelBestScore(level)) {
      await _prefs.setInt('best_score_$level', score);
    }
    final bestSeconds = getLevelBestSeconds(level);
    if (bestSeconds == null || seconds < bestSeconds) {
      await _prefs.setInt('best_time_$level', seconds);
    }

    // Overall
    await incrementGamesAndWins();
    if (score > getHighScore()) await setHighScore(score);
    final timeText = AppConstants.formatTime(seconds);
    if (!hasBestTime() || seconds < AppConstants.parseTime(getBestTime())) {
      await setBestTime(timeText);
    }

    // Last result (read by the result page)
    await setScore(score);
    await setMoves(moves);
    await setTime(timeText);

    // Recent games (newest first)
    final list = List<String>.from(_prefs.getStringList('history') ?? const []);
    list.insert(
      0,
      GameRecord(
        level: level,
        theme: theme,
        score: score,
        moves: moves,
        seconds: seconds,
        playedAt: DateTime.now(),
      ).encode(),
    );
    if (list.length > historyLimit) list.removeRange(historyLimit, list.length);
    await _prefs.setStringList('history', list);
  }

  /// Call when the player quits a game after making at least one move.
  static Future<void> recordQuit(String level) async {
    await _prefs.setInt('games_$level', getLevelGames(level) + 1);
    await incrementGames();
  }

  static List<GameRecord> getHistory() {
    final raw = _prefs.getStringList('history') ?? const <String>[];
    return raw.map(GameRecord.tryDecode).whereType<GameRecord>().toList();
  }

  static Future<void> clearStatistics() async {
    await _prefs.remove('games');
    await _prefs.remove('wins');
    await _prefs.remove('highScore');
    await _prefs.remove('bestTime');
    await _prefs.remove('history');
    for (final level in _levels) {
      await _prefs.remove('games_$level');
      await _prefs.remove('wins_$level');
      await _prefs.remove('best_score_$level');
      await _prefs.remove('best_time_$level');
    }
  }
}