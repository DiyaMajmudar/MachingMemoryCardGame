import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CardWidget extends StatelessWidget {
  final String symbol;
  final bool isFlipped;
  final bool isMatched;
  final VoidCallback onTap;

  const CardWidget({
    super.key,
    required this.symbol,
    required this.isFlipped,
    required this.isMatched,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final showFace = isFlipped || isMatched;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: isMatched ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutBack,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: showFace ? 1 : 0),
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeInOut,
          builder: (context, value, _) {
            final angle = value * math.pi;
            final isFront = value >= 0.5;
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..rotateY(angle),
              child: isFront
                  ? Transform(
                alignment: Alignment.center,
                transform: Matrix4.rotationY(math.pi),
                child: _front(),
              )
                  : _back(),
            );
          },
        ),
      ),
    );
  }

  /// Face-down side: flat purple with a "?" badge.
  Widget _back() {
    return LayoutBuilder(
      builder: (context, c) {
        final size = math.min(c.maxWidth, c.maxHeight);
        return Container(
          decoration: BoxDecoration(
            color: AppColors.cardBackEnd,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.30),
              width: 1.2,
            ),
          ),
          alignment: Alignment.center,
          child: Container(
            width: size * 0.56,
            height: size * 0.56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.30)),
            ),
            child: Text(
              '?',
              style: AppTheme.title(size: size * 0.30)
                  .copyWith(color: Colors.white.withValues(alpha: 0.9)),
            ),
          ),
        );
      },
    );
  }

  /// Face-up side: white card with the picture. Matched cards turn mint
  /// with a teal border.
  Widget _front() {
    return LayoutBuilder(
      builder: (context, c) {
        final size = math.min(c.maxWidth, c.maxHeight);
        return Container(
          decoration: BoxDecoration(
            color: isMatched ? const Color(0xFFE6FFF5) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isMatched ? AppColors.teal : Colors.white,
              width: isMatched ? 2.5 : 1.2,
            ),
          ),
          alignment: Alignment.center,
          child: Text(symbol, style: TextStyle(fontSize: size * 0.5)),
        );
      },
    );
  }
}