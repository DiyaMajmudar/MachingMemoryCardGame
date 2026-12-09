import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Flat card used for all grouped content.
class SurfaceCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Color? color;
  final double radius;

  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderColor,
    this.color,
    this.radius = 18,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppColors.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: borderColor ?? AppColors.border,
          width: borderColor == null ? 1 : 1.6,
        ),
      ),
      child: child,
    );
  }
}

/// Small rounded icon button used for back / pause / restart / settings.
class GlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const GlassIconButton({super.key, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}

/// Top bar of a page: back button + title (+ optional subtitle / trailing).
class ScreenHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final Widget? trailing;

  const ScreenHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          if (onBack != null) ...[
            GlassIconButton(
              icon: Icons.chevron_left_rounded,
              onTap: onBack!,
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTheme.heading(size: 20)),
                if (subtitle != null)
                  Text(subtitle!, style: AppTheme.body(size: 12)),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Bottom bar with the page's main buttons. Handles the phone's bottom inset.
/// Several children are placed side by side, or stacked if stacked = true.
class FooterBar extends StatelessWidget {
  final List<Widget> children;
  final bool stacked;

  const FooterBar({super.key, required this.children, this.stacked = false});

  @override
  Widget build(BuildContext context) {
    final asColumn = stacked || children.length == 1;
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        items.add(SizedBox(width: asColumn ? 0 : 12, height: asColumn ? 12 : 0));
      }
      items.add(asColumn ? children[i] : Expanded(child: children[i]));
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.20),
        border: const Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          child: asColumn
              ? Column(mainAxisSize: MainAxisSize.min, children: items)
              : Row(children: items),
        ),
      ),
    );
  }
}

/// Centers content vertically, and scrolls if the screen is too short.
class ScrollCenter extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const ScrollCenter({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: padding,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(0, box.maxHeight - padding.vertical),
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}

/// App icon: flat purple rounded square with a cards icon.
class AppLogo extends StatelessWidget {
  final double size;

  const AppLogo({super.key, this.size = 96});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.cardBackEnd,
        borderRadius: BorderRadius.circular(size * 0.3),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Icon(Icons.style_rounded, size: size * 0.52, color: Colors.white),
    );
  }
}

/// Round avatar showing the player's first letter on their chosen colour.
class AvatarCircle extends StatelessWidget {
  final String name;
  final Color color;
  final double size;

  const AvatarCircle({
    super.key,
    required this.name,
    this.color = AppColors.gold,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final initial = trimmed.isEmpty ? '?' : trimmed[0].toUpperCase();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      child: Text(
        initial,
        style: AppTheme.heading(size: size * 0.42)
            .copyWith(color: AppColors.onGold),
      ),
    );
  }
}