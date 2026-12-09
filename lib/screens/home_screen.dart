import 'package:flutter/material.dart';

import '../models/theme_data_model.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_bg.dart';
import '../widgets/glass_container.dart';
import '../widgets/gradient_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<void> _open(String route) async {
    await Navigator.pushNamed(context, route);
    if (mounted) setState(() {}); // refresh name, stats, theme, dark mode
  }

  Future<void> _pickTheme() async {
    final picked = await showModalBottomSheet<GameTheme>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.75,
        maxWidth: 480,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (c) => _ThemeSheet(current: StorageService.getTheme()),
    );
    if (picked != null) {
      await StorageService.setTheme(picked.name);
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = StorageService.getPlayerName();
    final avatar = AppColors.avatarAt(StorageService.getAvatarIndex());
    final high = StorageService.getHighScore();
    final bestTime =
    StorageService.hasBestTime() ? StorageService.getBestTime() : '--:--';
    final theme = GameTheme.byName(StorageService.getTheme());
    final samples = theme.items.take(4).toList();

    return Scaffold(
      body: AppBackground(
        darkMode: StorageService.getDarkMode(),
        child: Column(
          children: [
            // ---------- Header ----------
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 16, 8),
                child: Row(
                  children: [
                    AvatarCircle(name: name, color: avatar, size: 44),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Welcome back', style: AppTheme.body(size: 12)),
                          Text(
                            name.isEmpty ? 'Player' : name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.heading(size: 17),
                          ),
                        ],
                      ),
                    ),
                    GlassIconButton(
                      icon: Icons.settings_rounded,
                      onTap: () => _open('/settings'),
                    ),
                  ],
                ),
              ),
            ),

            // ---------- Content ----------
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _StatTile(
                          icon: Icons.star_rounded,
                          label: 'High score',
                          value: high == 0 ? '--' : '$high',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatTile(
                          icon: Icons.timer_rounded,
                          label: 'Best time',
                          value: bestTime,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  GestureDetector(
                    onTap: _pickTheme,
                    child: SurfaceCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text('Card theme',
                                  style: AppTheme.heading(size: 15)),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.gold,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  theme.name,
                                  style: AppTheme.heading(size: 12)
                                      .copyWith(color: AppColors.onGold),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          LayoutBuilder(
                            builder: (context, box) {
                              const gap = 10.0;
                              // Cards never get bigger than 64 px wide.
                              final tile = ((box.maxWidth - gap * 3) / 4)
                                  .clamp(40.0, 64.0)
                                  .toDouble();
                              return Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  for (var i = 0; i < samples.length; i++) ...[
                                    if (i > 0) const SizedBox(width: gap),
                                    Container(
                                      width: tile,
                                      height: tile * 1.15,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        samples[i],
                                        style: TextStyle(fontSize: tile * 0.5),
                                      ),
                                    ),
                                  ],
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Text(
                                'Tap to browse ${GameTheme.all.length} themes',
                                style: AppTheme.body(size: 12),
                              ),
                              const Spacer(),
                              const Icon(Icons.chevron_right_rounded,
                                  color: AppColors.textMuted, size: 20),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ---------- Footer ----------
            FooterBar(
              stacked: true,
              children: [
                GradientButton(
                  text: 'Play',
                  icon: Icons.play_arrow_rounded,
                  onPressed: () => _open('/difficulty'),
                ),
                Row(
                  children: [
                    Expanded(
                      child: GhostButton(
                        text: 'How to play',
                        height: 46,
                        icon: Icons.menu_book_rounded,
                        onPressed: () => _open('/instructions'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GhostButton(
                        text: 'Statistics',
                        height: 46,
                        icon: Icons.bar_chart_rounded,
                        onPressed: () => _open('/statistics'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: AppColors.gold, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(value, style: AppTheme.heading(size: 18)),
                ),
                Text(label, style: AppTheme.body(size: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeSheet extends StatelessWidget {
  final String current;

  const _ThemeSheet({required this.current});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 14),
          Text('Choose card theme', style: AppTheme.heading(size: 18)),
          const SizedBox(height: 10),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              itemCount: GameTheme.all.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final t = GameTheme.all[i];
                final selected = t.name == current;
                return GestureDetector(
                  onTap: () => Navigator.pop(context, t),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.gold.withValues(alpha: 0.12)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected ? AppColors.gold : AppColors.border,
                        width: selected ? 1.6 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(t.name, style: AppTheme.heading(size: 15)),
                        ),
                        Text(
                          t.items.take(4).join(' '),
                          style: const TextStyle(fontSize: 18),
                        ),
                        if (selected) ...[
                          const SizedBox(width: 10),
                          const Icon(Icons.check_circle_rounded,
                              color: AppColors.gold, size: 22),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}