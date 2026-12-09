class GameTheme {
  final String name;
  final List<String> items;

  const GameTheme(this.name, this.items);

  static const List<GameTheme> _base = [
    GameTheme('😀 Emojis', ['😀', '😎', '😍', '🤩', '😴', '🤖', '👻', '🎃', '🥳', '😜']),
    GameTheme('🐶 Animals', ['🐶', '🐱', '🐼', '🦊', '🐯', '🐸', '🐵', '🦁', '🐰', '🐨']),
    GameTheme('🍎 Fruits', ['🍎', '🍌', '🍇', '🍓', '🍉', '🍍', '🥝', '🍒', '🍑', '🍋']),
    GameTheme('🚗 Vehicles', ['🚗', '🚕', '🚌', '🚓', '🚑', '🚒', '🚜', '🚲', '🚁', '🛵']),
    GameTheme('🍔 Food', ['🍔', '🍕', '🌮', '🍣', '🍩', '🍦', '🍿', '🥐', '🍜', '🧁']),
    GameTheme('⚽ Sports', ['⚽', '🏀', '🏈', '⚾', '🎾', '🏐', '🏓', '🏸', '🥊', '🎳']),
    GameTheme('🪐 Space', ['🚀', '🌍', '🌙', '⭐', '🌞', '🪐', '🛸', '👽', '🌠', '🔭']),
    GameTheme('🌸 Nature', ['🌸', '🌻', '🌹', '🌵', '🍀', '🌴', '🍄', '🌈', '🍁', '🌷']),
    GameTheme('🎸 Music', ['🎸', '🎹', '🥁', '🎺', '🎻', '🎤', '🎧', '🎮', '🎲', '🎯']),
    GameTheme('🐠 Ocean', ['🐠', '🐬', '🐙', '🦀', '🐢', '🦈', '🐳', '🦑', '🐡', '🐚']),
  ];

  /// All themes, plus a mix of every symbol (duplicates removed).
  static final List<GameTheme> all = [
    ..._base,
    GameTheme(
      '🎲 Surprise Mix',
      _base.expand((t) => t.items).toSet().toList(),
    ),
  ];

  static GameTheme byName(String name) =>
      all.firstWhere((t) => t.name == name, orElse: () => all.first);
}

class MemoryCard {
  final int id;
  final String symbol;
  bool isFlipped;
  bool isMatched;

  MemoryCard({
    required this.id,
    required this.symbol,
    this.isFlipped = false,
    this.isMatched = false,
  });
}