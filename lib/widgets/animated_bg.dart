import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Flat page background used by every screen.
class AppBackground extends StatelessWidget {
  final Widget child;
  final bool darkMode;

  const AppBackground({
    super.key,
    required this.child,
    this.darkMode = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: ColoredBox(
        color: darkMode ? AppColors.backgroundDark : AppColors.background,
        child: child,
      ),
    );
  }
}

/// Old name, kept so pages not yet redesigned keep working.
class AnimatedGradientBackground extends AppBackground {
  const AnimatedGradientBackground({
    super.key,
    required super.child,
    super.darkMode,
  });
}