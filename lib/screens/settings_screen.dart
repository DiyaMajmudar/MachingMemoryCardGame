import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/sound_manager.dart';
import '../widgets/animated_bg.dart';
import '../widgets/glass_container.dart';
import '../widgets/glow_switch.dart';
import '../widgets/gradient_button.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool _sound;
  late bool _music;
  late bool _dark;
  late double _musicVol;
  late double _sfxVol;

  @override
  void initState() {
    super.initState();
    _sound = StorageService.getSound();
    _music = StorageService.getMusic();
    _dark = StorageService.getDarkMode();
    _musicVol = StorageService.getMusicVolume();
    _sfxVol = StorageService.getSfxVolume();
  }

  Future<void> _changePlayer() async {
    await Navigator.pushNamed(context, '/enter-name');
    if (mounted) setState(() {});
  }

  Widget _iconBox(IconData icon) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: AppColors.gold, size: 20),
    );
  }

  Widget _volume({
    required double value,
    required ValueChanged<double> onChanged,
    required ValueChanged<double> onChangeEnd,
  }) {
    return Row(
      children: [
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              activeTrackColor: AppColors.gold,
              inactiveTrackColor: Colors.white.withValues(alpha: 0.20),
              thumbColor: AppColors.gold,
              overlayColor: AppColors.gold.withValues(alpha: 0.15),
            ),
            child: Slider(
              value: value,
              onChanged: onChanged,
              onChangeEnd: onChangeEnd,
            ),
          ),
        ),
        SizedBox(
          width: 44,
          child: Text(
            '${(value * 100).round()}%',
            textAlign: TextAlign.right,
            style: AppTheme.body(size: 12),
          ),
        ),
      ],
    );
  }

  /// A card with a switch, and (optionally) a volume slider underneath.
  Widget _switchCard({
    required IconData icon,
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
    Widget? below,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SurfaceCard(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          children: [
            Row(
              children: [
                _iconBox(icon),
                const SizedBox(width: 12),
                Expanded(child: Text(label, style: AppTheme.heading(size: 15))),
                GlowSwitch(value: value, onChanged: onChanged),
              ],
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              alignment: Alignment.topCenter,
              child: (value && below != null) ? below : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = StorageService.getPlayerName();
    final avatar = AppColors.avatarAt(StorageService.getAvatarIndex());

    return Scaffold(
      body: AppBackground(
        darkMode: _dark,
        child: Column(
          children: [
            SafeArea(
              bottom: false,
              child: ScreenHeader(
                title: 'Settings',
                subtitle: 'Sound, look and player',
                onBack: () => Navigator.pop(context),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                children: [
                  _switchCard(
                    icon: Icons.volume_up_rounded,
                    label: 'Sound effects',
                    value: _sound,
                    onChanged: (v) {
                      setState(() => _sound = v);
                      StorageService.setSound(v);
                    },
                    below: _volume(
                      value: _sfxVol,
                      onChanged: (v) => setState(() => _sfxVol = v),
                      onChangeEnd: (v) async {
                        await StorageService.setSfxVolume(v);
                        SoundManager.playFlip(); // preview the new volume
                      },
                    ),
                  ),
                  _switchCard(
                    icon: Icons.music_note_rounded,
                    label: 'Background music',
                    value: _music,
                    onChanged: (v) async {
                      setState(() => _music = v);
                      await StorageService.setMusic(v);
                      SoundManager.updateMusic();
                    },
                    below: _volume(
                      value: _musicVol,
                      onChanged: (v) {
                        setState(() => _musicVol = v);
                        SoundManager.setMusicVolume(v);
                      },
                      onChangeEnd: (v) => StorageService.setMusicVolume(v),
                    ),
                  ),
                  _switchCard(
                    icon: Icons.dark_mode_rounded,
                    label: 'Dark mode',
                    value: _dark,
                    onChanged: (v) {
                      setState(() => _dark = v);
                      StorageService.setDarkMode(v);
                    },
                  ),
                  SurfaceCard(
                    padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
                    child: Row(
                      children: [
                        AvatarCircle(name: name, color: avatar, size: 36),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Player', style: AppTheme.body(size: 11)),
                              Text(
                                name.isEmpty ? 'Not set' : name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.heading(size: 15),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: _changePlayer,
                          child: Text(
                            'Change',
                            style: AppTheme.heading(size: 14)
                                .copyWith(color: AppColors.gold),
                          ),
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
                  text: 'Done',
                  icon: Icons.check_rounded,
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}