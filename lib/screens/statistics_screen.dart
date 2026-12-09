import 'package:flutter/material.dart';

import '../models/game_record.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/animated_bg.dart';
import '../widgets/glass_container.dart';
import '../widgets/gradient_button.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  static const Map<String, Color> _colors = {
    'easy': AppColors.teal,
    'medium': AppColors.gold,
    'hard': AppColors.pink,
  };

  static const Map<String, IconData> _icons = {
    'easy': Icons.eco_rounded,
    'medium': Icons.local_fire_department_rounded,
    'hard': Icons.diamond_rounded,
  };

  Future<void> _reset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Reset statistics?'),
        content: const Text(
            'This clears games played, wins, high score, best times and recent games on this phone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await StorageService.clearStatistics();
      if (mounted) setState(() {});
    }
  }

  Widget _highlight(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(label, style: AppTheme.body(size: 12)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: AppTheme.title(size: 30).copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _recentRow(GameRecord r, {required bool last}) {
    final d = Difficulty.fromKey(r.level);
    final color = _colors[r.level] ?? AppColors.teal;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_icons[r.level] ?? Icons.eco_rounded,
                color: AppColors.onGold, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(d.label, style: AppTheme.heading(size: 14)),
                Text(r.dayLabel, style: AppTheme.body(size: 11)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${r.score}', style: AppTheme.heading(size: 14)),
              Text(AppConstants.formatTime(r.seconds),
                  style: AppTheme.body(size: 11)),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final games = StorageService.getGames();
    final wins = StorageService.getWins();
    final winRate = games == 0 ? 0 : (wins * 100 / games).round();
    final high = StorageService.getHighScore();
    final history = StorageService.getHistory();

    return Scaffold(
      body: AppBackground(
        darkMode: StorageService.getDarkMode(),
        child: Column(
          children: [
            SafeArea(
              bottom: false,
              child: ScreenHeader(
                title: 'Statistics',
                subtitle: '$games games played, $wins won',
                onBack: () => Navigator.pop(context),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                children: [
                  SurfaceCard(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Row(
                      children: [
                        _highlight(
                          'High score',
                          high == 0 ? '--' : '$high',
                          Colors.white,
                        ),
                        Container(
                            width: 1, height: 46, color: AppColors.border),
                        _highlight('Win rate', '$winRate%', AppColors.teal),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 8),
                    child: Text('Recent games', style: AppTheme.body(size: 13)),
                  ),
                  SurfaceCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: history.isEmpty
                        ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text(
                          'No games yet. Play one and it shows up here.',
                          textAlign: TextAlign.center,
                          style: AppTheme.body(size: 13),
                        ),
                      ),
                    )
                        : Column(
                      children: [
                        for (var i = 0; i < history.length; i++)
                          _recentRow(history[i],
                              last: i == history.length - 1),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            FooterBar(
              children: [
                GhostButton(
                  text: 'Reset',
                  icon: Icons.delete_outline_rounded,
                  onPressed: _reset,
                ),
                GradientButton(
                  text: 'Play now',
                  icon: Icons.play_arrow_rounded,
                  onPressed: () =>
                      Navigator.pushReplacementNamed(context, '/difficulty'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}