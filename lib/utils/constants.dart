class Difficulty {
  final String key;
  final String label;
  final String emoji;
  final int cols;
  final int rows;
  final int previewSeconds;
  final double multiplier;

  const Difficulty({
    required this.key,
    required this.label,
    required this.emoji,
    required this.cols,
    required this.rows,
    required this.previewSeconds,
    required this.multiplier,
  });

  int get cards => cols * rows;
  int get pairs => cards ~/ 2;
  String get description => '$pairs pairs  |  $cards cards';

  static const easy = Difficulty(
    key: 'easy',
    label: 'Easy',
    emoji: '🌱',
    cols: 3,
    rows: 4,
    previewSeconds: 2,
    multiplier: 1.0,
  );
  static const medium = Difficulty(
    key: 'medium',
    label: 'Medium',
    emoji: '🔥',
    cols: 4,
    rows: 4,
    previewSeconds: 2,
    multiplier: 1.5,
  );
  static const hard = Difficulty(
    key: 'hard',
    label: 'Hard',
    emoji: '💎',
    cols: 4,
    rows: 5,
    previewSeconds: 3,
    multiplier: 2.0,
  );

  static const List<Difficulty> all = [easy, medium, hard];

  static Difficulty fromKey(String key) =>
      all.firstWhere((d) => d.key == key, orElse: () => easy);
}

class AppConstants {
  static const String appName = 'Memory Match';

  /// Name of the Google Sheet TAB where results are saved.
  /// Change it here (and nowhere else) to rename it.
  /// The Apps Script creates the tab automatically if it does not exist.
  static const String sheetName = 'Memory Match Results';

  static const int minNameLength = 2;
  static const int maxNameLength = 15;

  static String formatTime(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  static int parseTime(String text) {
    final parts = text.split(':');
    if (parts.length != 2) return 0;
    final m = int.tryParse(parts[0]) ?? 0;
    final s = int.tryParse(parts[1]) ?? 0;
    return m * 60 + s;
  }

  /// Perfect game = pairs * 100. Extra moves and seconds reduce it.
  /// Harder levels multiply the result.
  static int calculateScore({
    required int pairs,
    required int moves,
    required int seconds,
    required double multiplier,
  }) {
    final extraMoves = (moves - pairs).clamp(0, 1000);
    final raw = pairs * 100 - extraMoves * 10 - seconds * 2;
    final floor = pairs * 20;
    final base = raw < floor ? floor : raw;
    return (base * multiplier).round();
  }
}