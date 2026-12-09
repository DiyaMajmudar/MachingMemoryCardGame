import 'package:flutter_test/flutter_test.dart';
import 'package:matching_cards/models/theme_data_model.dart';
import 'package:matching_cards/utils/constants.dart';

void main() {
  test('every theme has enough symbols for the hardest level', () {
    for (final theme in GameTheme.all) {
      expect(theme.items.length, greaterThanOrEqualTo(Difficulty.hard.pairs));
    }
  });

  test('time helpers round-trip', () {
    expect(AppConstants.formatTime(75), '01:15');
    expect(AppConstants.parseTime('01:15'), 75);
  });

  test('score never drops below the floor', () {
    final score = AppConstants.calculateScore(
      pairs: 6,
      moves: 100,
      seconds: 999,
      multiplier: 1,
    );
    expect(score, 120);
  });
}