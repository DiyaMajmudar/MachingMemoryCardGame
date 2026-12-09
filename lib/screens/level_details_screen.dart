import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/animated_bg.dart';
import '../widgets/glass_container.dart';
import '../widgets/gradient_button.dart';

class LevelDetailsScreen extends StatefulWidget {
  const LevelDetailsScreen({super.key});

  @override
  State<LevelDetailsScreen> createState() => _LevelDetailsScreenState();
}

class _LevelDetailsScreenState extends State<LevelDetailsScreen> {
  late String _selected;

  @override
  void initState() {
    super.initState();
    _selected = StorageService.getDifficulty();
  }

  void _select(Difficulty d) {
    setState(() => _selected = d.key);
    StorageService.setDifficulty(d.key);
  }

  Widget _tabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          for (final d in Difficulty.all)
            Expanded(
              child: GestureDetector(
                onTap: () => _select(d),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: d.key == _selected ? AppColors.gold : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    d.label,
                    style: AppTheme.heading(size: 13).copyWith(
                      color: d.key == _selected ? AppColors.onGold : Colors.white,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _preview(Difficulty d) {
    return SurfaceCard(
      child: Column(
        children: [
          SizedBox(
            width: d.cols * 52.0,
            child: GridView.count(
              crossAxisCount: d.cols,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              childAspectRatio: 0.85,
              children: List.generate(
                d.cards,
                    (_) => Container(
                  decoration: BoxDecoration(
                    color: AppColors.cardBackEnd,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25)),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text('${d.cols} x ${d.rows} board', style: AppTheme.body(size: 12)),
        ],
      ),
    );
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
          Text(value, style: AppTheme.heading(size: 14)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = Difficulty.fromKey(_selected);
    final bestSeconds = StorageService.getLevelBestSeconds(d.key);
    final bestScore = StorageService.getLevelBestScore(d.key);

    return Scaffold(
      body: AppBackground(
        darkMode: StorageService.getDarkMode(),
        child: Column(
          children: [
            SafeArea(
              bottom: false,
              child: ScreenHeader(
                title: 'Level details',
                subtitle: 'Check the board, then start',
                onBack: () => Navigator.pop(context),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                children: [
                  _tabs(),
                  const SizedBox(height: 16),
                  _preview(d),
                  const SizedBox(height: 16),
                  SurfaceCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        _row('Pairs', '${d.pairs}'),
                        _row('Memorise time', '${d.previewSeconds} s'),
                        _row('Score bonus',
                            'x${d.multiplier.toStringAsFixed(1)}'),
                        _row(
                          'Your best time',
                          bestSeconds == null
                              ? '--:--'
                              : AppConstants.formatTime(bestSeconds),
                        ),
                        _row(
                          'Your best score',
                          bestScore == 0 ? '--' : '$bestScore',
                          last: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            FooterBar(
              children: [
                GradientButton(
                  text: 'Start game',
                  icon: Icons.play_arrow_rounded,
                  onPressed: () => Navigator.pushNamed(context, '/game'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}