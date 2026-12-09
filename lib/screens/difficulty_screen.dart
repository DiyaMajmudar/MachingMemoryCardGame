import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/animated_bg.dart';
import '../widgets/glass_container.dart';
import '../widgets/gradient_button.dart';

class DifficultyScreen extends StatefulWidget {
  const DifficultyScreen({super.key});

  @override
  State<DifficultyScreen> createState() => _DifficultyScreenState();
}

class _DifficultyScreenState extends State<DifficultyScreen> {
  late String _selected;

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

  @override
  void initState() {
    super.initState();
    _selected = StorageService.getDifficulty();
  }

  Future<void> _continue() async {
    await StorageService.setDifficulty(_selected);
    if (!mounted) return;
    await Navigator.pushNamed(context, '/level-details');
    // The player may have switched level on the details page.
    if (mounted) setState(() => _selected = StorageService.getDifficulty());
  }

  Widget _levelCard(Difficulty d) {
    final color = _colors[d.key]!;
    final selected = d.key == _selected;

    return GestureDetector(
      onTap: () => setState(() => _selected = d.key),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.12) : AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? color : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(_icons[d.key], color: AppColors.onGold, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(d.label, style: AppTheme.heading(size: 17)),
                  const SizedBox(height: 2),
                  Text(d.description, style: AppTheme.body(size: 13)),
                ],
              ),
            ),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: selected ? 1 : 0,
              child: Icon(Icons.check_circle_rounded, color: color, size: 26),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        darkMode: StorageService.getDarkMode(),
        child: Column(
          children: [
            SafeArea(
              bottom: false,
              child: ScreenHeader(
                title: 'Choose level',
                subtitle: 'More cards, bigger score',
                onBack: () => Navigator.pop(context),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                children: [for (final d in Difficulty.all) _levelCard(d)],
              ),
            ),
            FooterBar(
              children: [
                GradientButton(
                  text: 'Continue',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: _continue,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}