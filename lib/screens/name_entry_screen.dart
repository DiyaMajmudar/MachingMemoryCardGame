import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/animated_bg.dart';
import '../widgets/glass_container.dart';
import '../widgets/gradient_button.dart';

class NameEntryScreen extends StatefulWidget {
  const NameEntryScreen({super.key});

  @override
  State<NameEntryScreen> createState() => _NameEntryScreenState();
}

class _NameEntryScreenState extends State<NameEntryScreen> {
  final TextEditingController _controller = TextEditingController();
  String? _error;
  late int _avatarIndex;

  @override
  void initState() {
    super.initState();
    _controller.text = StorageService.getPlayerName();
    _avatarIndex = StorageService.getAvatarIndex();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _controller.text.trim();
    if (name.length < AppConstants.minNameLength) {
      setState(() => _error =
      'Enter at least ${AppConstants.minNameLength} characters');
      return;
    }
    await StorageService.setPlayerName(name);
    await StorageService.setAvatarIndex(_avatarIndex);
    if (!mounted) return;
    if (Navigator.canPop(context)) {
      Navigator.pop(context); // opened from Settings
    } else {
      Navigator.pushReplacementNamed(context, '/'); // first launch
    }
  }

  Widget _colorDot(int i) {
    final selected = i == _avatarIndex;
    return GestureDetector(
      onTap: () => setState(() => _avatarIndex = i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 38,
        height: 38,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? Colors.white : Colors.transparent,
            width: 2,
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.avatarAt(i),
          ),
        ),
      ),
    );
  }

  OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    final canGoBack = Navigator.canPop(context);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: AppBackground(
        darkMode: StorageService.getDarkMode(),
        child: Column(
          children: [
            SafeArea(
              bottom: false,
              child: canGoBack
                  ? ScreenHeader(
                title: 'Your player',
                onBack: () => Navigator.pop(context),
              )
                  : const SizedBox(height: 16),
            ),
            Expanded(
              child: ScrollCenter(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AvatarCircle(
                      name: _controller.text,
                      color: AppColors.avatarAt(_avatarIndex),
                      size: 84,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < AppColors.avatarColors.length; i++)
                          _colorDot(i),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Text('Create your player', style: AppTheme.heading(size: 22)),
                    const SizedBox(height: 6),
                    Text(
                      'Pick a colour and enter your name.',
                      textAlign: TextAlign.center,
                      style: AppTheme.body(size: 13),
                    ),
                    const SizedBox(height: 22),
                    TextField(
                      controller: _controller,
                      maxLength: AppConstants.maxNameLength,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _submit(),
                      onChanged: (_) => setState(() => _error = null),
                      style: AppTheme.heading(size: 17),
                      decoration: InputDecoration(
                        counterText: '',
                        hintText: 'Your name',
                        hintStyle: AppTheme.body(size: 15),
                        errorText: _error,
                        filled: true,
                        fillColor: AppColors.surface,
                        prefixIcon: const Icon(Icons.person_rounded,
                            color: AppColors.gold),
                        enabledBorder: _border(AppColors.border),
                        focusedBorder: _border(AppColors.gold, 1.6),
                        errorBorder: _border(AppColors.pink),
                        focusedErrorBorder: _border(AppColors.pink, 1.6),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            FooterBar(
              children: [
                GradientButton(
                  text: 'Continue',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: _submit,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}