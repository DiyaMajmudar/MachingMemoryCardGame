import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_bg.dart';
import '../widgets/glass_container.dart';
import '../widgets/gradient_button.dart';

class InstructionsScreen extends StatefulWidget {
  const InstructionsScreen({super.key});

  @override
  State<InstructionsScreen> createState() => _InstructionsScreenState();
}

class _InstructionsScreenState extends State<InstructionsScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  static const List<(IconData, String, String)> _steps = [
    (
    Icons.visibility_rounded,
    'Memorise',
    'All cards show for a few seconds at the start. Remember where each picture is.'
    ),
    (
    Icons.touch_app_rounded,
    'Flip two cards',
    'Tap a card to flip it, then tap a second card.'
    ),
    (
    Icons.check_circle_rounded,
    'Make a pair',
    'If both pictures match, they stay open. If not, they flip back.'
    ),
    (
    Icons.grid_view_rounded,
    'Clear the board',
    'Find every pair using as few moves and as little time as you can.'
    ),
    (
    Icons.emoji_events_rounded,
    'Score points',
    'Fewer moves and a faster time give a higher score. Harder levels multiply it.'
    ),
  ];

  bool get _isLast => _page == _steps.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_isLast) {
      Navigator.pushReplacementNamed(context, '/difficulty');
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Widget _dots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < _steps.length; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == _page ? 22 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == _page
                  ? AppColors.gold
                  : Colors.white.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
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
                title: 'How to play',
                subtitle: 'Step ${_page + 1} of ${_steps.length}',
                onBack: () => Navigator.pop(context),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _steps.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) {
                  final step = _steps[i];
                  return ScrollCenter(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.gold.withValues(alpha: 0.15),
                          ),
                          child: Icon(step.$1, size: 60, color: AppColors.gold),
                        ),
                        const SizedBox(height: 28),
                        Text(step.$2, style: AppTheme.title(size: 26)),
                        const SizedBox(height: 12),
                        Text(
                          step.$3,
                          textAlign: TextAlign.center,
                          style: AppTheme.body(size: 15)
                              .copyWith(height: 1.5),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _dots(),
            ),
            FooterBar(
              children: [
                GhostButton(
                  text: 'Home',
                  icon: Icons.home_rounded,
                  onPressed: () => Navigator.pushNamedAndRemoveUntil(
                      context, '/', (route) => false),
                ),
                GradientButton(
                  text: _isLast ? 'Play game' : 'Next',
                  icon: _isLast
                      ? Icons.play_arrow_rounded
                      : Icons.arrow_forward_rounded,
                  onPressed: _next,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}