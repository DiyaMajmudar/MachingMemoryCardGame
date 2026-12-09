import 'dart:async';
import 'package:flutter/material.dart';

import '../services/google_sheet_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/animated_bg.dart';
import '../widgets/glass_container.dart';
import '../widgets/gradient_button.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late final String _player;
  late final int _score;
  late final int _moves;
  late final String _time;
  late final String _themeName;
  late final Difficulty _difficulty;
  late final bool _isHighScore;
  late final String _bestTime;

  @override
  void initState() {
    super.initState();
    _player = StorageService.getPlayerName();
    _score = StorageService.getScore();
    _moves = StorageService.getMoves();
    _time = StorageService.getTime();
    _difficulty = Difficulty.fromKey(StorageService.getDifficulty());

    final history = StorageService.getHistory();
    _themeName =
    history.isNotEmpty ? history.first.theme : StorageService.getTheme();

    _isHighScore = _score > 0 && _score >= StorageService.getHighScore();

    final bestSeconds = StorageService.getLevelBestSeconds(_difficulty.key);
    _bestTime =
    bestSeconds == null ? '--:--' : AppConstants.formatTime(bestSeconds);

    // Silent upload: no message on screen.
    unawaited(_uploadSilently());
  }

  /// Tries once, then once more after 3 seconds. Never shows anything.
  Future<void> _uploadSilently() async {
    for (var attempt = 0; attempt < 2; attempt++) {
      final ok = await GoogleSheetService.saveGameResult(
        player: _player,
        score: _score,
        moves: _moves,
        time: _time,
        mode: _difficulty.label,
        result: 'Win',
      );
      if (ok) return;
      await Future.delayed(const Duration(seconds: 3));
    }
  }

  void _goHome() {
    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
  }

  Widget _row(String label, String value, {bool last = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Text(label, style: AppTheme.body(size: 14)),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.heading(size: 14),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goHome();
      },
      child: Scaffold(
        body: AppBackground(
          darkMode: StorageService.getDarkMode(),
          child: Column(
            children: [
              SafeArea(
                bottom: false,
                child: ScreenHeader(
                  title: 'Result',
                  subtitle: _player.isEmpty
                      ? 'You won!'
                      : 'Well done, $_player!',
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  children: [
                    SurfaceCard(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Column(
                        children: [
                          Text('Score', style: AppTheme.body(size: 13)),
                          const SizedBox(height: 4),
                          Text('$_score', style: AppTheme.title(size: 44)),
                          if (_isHighScore) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppColors.gold.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AppColors.gold),
                              ),
                              child: Text(
                                'New high score',
                                style: AppTheme.heading(size: 12)
                                    .copyWith(color: AppColors.gold),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    SurfaceCard(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          _row('Level', _difficulty.label),
                          _row('Theme', _themeName),
                          _row('Moves', '$_moves'),
                          _row('Time', _time),
                          _row('Best time', _bestTime, last: true),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              FooterBar(
                children: [
                  GhostButton(
                    text: 'Home',
                    icon: Icons.home_rounded,
                    onPressed: _goHome,
                  ),
                  GradientButton(
                    text: 'Play again',
                    icon: Icons.refresh_rounded,
                    onPressed: () =>
                        Navigator.pushReplacementNamed(context, '/game'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}