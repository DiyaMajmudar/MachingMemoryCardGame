import 'dart:convert';

/// One finished game, stored for the "Recent games" list.
class GameRecord {
  final String level; // 'easy' | 'medium' | 'hard'
  final String theme;
  final int score;
  final int moves;
  final int seconds;
  final DateTime playedAt;

  const GameRecord({
    required this.level,
    required this.theme,
    required this.score,
    required this.moves,
    required this.seconds,
    required this.playedAt,
  });

  Map<String, dynamic> toJson() => {
    'level': level,
    'theme': theme,
    'score': score,
    'moves': moves,
    'seconds': seconds,
    'playedAt': playedAt.millisecondsSinceEpoch,
  };

  factory GameRecord.fromJson(Map<String, dynamic> j) => GameRecord(
    level: j['level'] as String? ?? 'easy',
    theme: j['theme'] as String? ?? '',
    score: j['score'] as int? ?? 0,
    moves: j['moves'] as int? ?? 0,
    seconds: j['seconds'] as int? ?? 0,
    playedAt: DateTime.fromMillisecondsSinceEpoch(j['playedAt'] as int? ?? 0),
  );

  String encode() => jsonEncode(toJson());

  static GameRecord? tryDecode(String text) {
    try {
      return GameRecord.fromJson(jsonDecode(text) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  /// "Today", "Yesterday", "3 days ago" or a date.
  String get dayLabel {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(playedAt.year, playedAt.month, playedAt.day);
    final diff = today.difference(day).inDays;
    if (diff <= 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (diff < 7) return '$diff days ago';
    return '${playedAt.day}/${playedAt.month}/${playedAt.year}';
  }
}