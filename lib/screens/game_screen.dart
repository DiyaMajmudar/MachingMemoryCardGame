import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/theme_data_model.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../utils/sound_manager.dart';
import '../widgets/animated_bg.dart';
import '../widgets/card_widget.dart';
import '../widgets/glass_container.dart';
import '../widgets/gradient_button.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  late Difficulty _difficulty;
  late GameTheme _theme;
  late List<MemoryCard> _cards;

  int? _firstIndex;
  bool _busy = true;
  bool _previewing = true;
  bool _finished = false;
  bool _paused = false;
  int _moves = 0;
  int _matched = 0;
  int _seconds = 0;
  int _gameToken = 0; // ignores delayed callbacks from an old round
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startNewGame();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  /// Pause automatically when the app goes to the background.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _pause();
  }

  // ---------------- Game logic ----------------

  void _startNewGame() {
    _timer?.cancel();
    _gameToken++;
    final token = _gameToken;

    _difficulty = Difficulty.fromKey(StorageService.getDifficulty());
    _theme = GameTheme.byName(StorageService.getTheme());

    final symbols = [..._theme.items]..shuffle();
    final chosen = symbols.take(_difficulty.pairs).toList();
    final deck = [...chosen, ...chosen]..shuffle();

    // Cards start face-up for the memorise preview.
    _cards = List.generate(
      deck.length,
          (i) => MemoryCard(id: i, symbol: deck[i], isFlipped: true),
    );

    _firstIndex = null;
    _moves = 0;
    _matched = 0;
    _seconds = 0;
    _finished = false;
    _paused = false;
    _previewing = true;
    _busy = true;

    Future.delayed(Duration(seconds: _difficulty.previewSeconds), () {
      if (!mounted || token != _gameToken) return;
      setState(() {
        for (final c in _cards) {
          c.isFlipped = false;
        }
        _previewing = false;
        _busy = false;
      });
      if (!_paused) _startTimer();
    });
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _seconds++);
    });
  }

  void _pause() {
    if (_paused || _finished || _previewing) return;
    _timer?.cancel();
    setState(() => _paused = true);
  }

  void _resume() {
    if (!_paused) return;
    setState(() => _paused = false);
    _startTimer();
  }

  void _onCardTap(int index) {
    if (_busy || _finished || _paused) return;
    final card = _cards[index];
    if (card.isFlipped || card.isMatched) return;

    SoundManager.playFlip();
    HapticFeedback.selectionClick();
    setState(() => card.isFlipped = true);

    if (_firstIndex == null) {
      _firstIndex = index;
      return;
    }

    final first = _firstIndex!;
    _firstIndex = null;
    _busy = true;
    setState(() => _moves++);
    final token = _gameToken;

    if (_cards[first].symbol == card.symbol) {
      Future.delayed(const Duration(milliseconds: 400), () {
        if (!mounted || token != _gameToken) return;
        SoundManager.playMatch();
        HapticFeedback.lightImpact();
        setState(() {
          _cards[first].isMatched = true;
          card.isMatched = true;
          _matched++;
          _busy = false;
        });
        if (_matched == _difficulty.pairs) {
          unawaited(_onWin());
        }
      });
    } else {
      Future.delayed(const Duration(milliseconds: 800), () {
        if (!mounted || token != _gameToken) return;
        SoundManager.playWrong();
        setState(() {
          _cards[first].isFlipped = false;
          card.isFlipped = false;
          _busy = false;
        });
      });
    }
  }

  Future<void> _onWin() async {
    _finished = true;
    _timer?.cancel();

    final score = AppConstants.calculateScore(
      pairs: _difficulty.pairs,
      moves: _moves,
      seconds: _seconds,
      multiplier: _difficulty.multiplier,
    );

    SoundManager.playWin();

    // Saves stats, best times and the recent games list.
    await StorageService.recordWin(
      level: _difficulty.key,
      theme: _theme.name,
      score: score,
      moves: _moves,
      seconds: _seconds,
    );

    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/result');
  }

  Future<void> _confirmExit() async {
    // Stop the clock while the dialog is open.
    final wasRunning = _timer?.isActive == true && !_paused;
    _timer?.cancel();

    final leave = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Quit this game?'),
        content: const Text('Your progress in this round will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Keep playing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Quit'),
          ),
        ],
      ),
    );

    if (leave != true || !mounted) {
      if (wasRunning && mounted && !_finished && !_paused) _startTimer();
      return;
    }
    if (!_finished && _moves > 0) {
      await StorageService.recordQuit(_difficulty.key); // a game, not a win
    }
    if (!mounted) return;
    Navigator.pop(context);
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_paused) {
          _resume();
        } else {
          _confirmExit();
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            AppBackground(
              darkMode: StorageService.getDarkMode(),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Column(
                    children: [
                      _topBar(),
                      const SizedBox(height: 14),
                      _hud(),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: _matched / _difficulty.pairs,
                          minHeight: 6,
                          backgroundColor: Colors.white.withValues(alpha: 0.15),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.teal),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 22,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          child: Text(
                            _previewing
                                ? 'Memorise the cards!'
                                : 'Find all the matching pairs',
                            key: ValueKey(_previewing),
                            style: AppTheme.body(size: 13),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Expanded(child: _grid()),
                    ],
                  ),
                ),
              ),
            ),
            // Full-page pause. It covers the board so cards can't be studied.
            if (_paused) Positioned.fill(child: _pausePage()),
          ],
        ),
      ),
    );
  }

  Widget _topBar() {
    return Row(
      children: [
        GlassIconButton(icon: Icons.chevron_left_rounded, onTap: _confirmExit),
        Expanded(
          child: Column(
            children: [
              Text(_difficulty.label, style: AppTheme.heading(size: 17)),
              Text(_theme.name, style: AppTheme.body(size: 12)),
            ],
          ),
        ),
        GlassIconButton(icon: Icons.pause_rounded, onTap: _pause),
        const SizedBox(width: 8),
        GlassIconButton(
          icon: Icons.refresh_rounded,
          onTap: () => setState(_startNewGame),
        ),
      ],
    );
  }

  Widget _hud() {
    return Row(
      children: [
        Expanded(
          child: _HudChip(
            value: AppConstants.formatTime(_seconds),
            label: 'Time',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: _HudChip(value: '$_moves', label: 'Moves')),
        const SizedBox(width: 10),
        Expanded(
          child: _HudChip(
            value: '$_matched/${_difficulty.pairs}',
            label: 'Pairs',
          ),
        ),
      ],
    );
  }

  Widget _grid() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: LayoutBuilder(
          builder: (context, c) {
            const spacing = 10.0;
            final cols = _difficulty.cols;
            final rows = _difficulty.rows;
            final cellW = (c.maxWidth - spacing * (cols - 1)) / cols;
            final cellH = (c.maxHeight - spacing * (rows - 1)) / rows;
            if (cellW <= 0 || cellH <= 0) return const SizedBox.shrink();

            return GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: _cards.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                mainAxisSpacing: spacing,
                crossAxisSpacing: spacing,
                childAspectRatio: cellW / cellH,
              ),
              itemBuilder: (context, i) {
                final card = _cards[i];
                return CardWidget(
                  symbol: card.symbol,
                  isFlipped: card.isFlipped,
                  isMatched: card.isMatched,
                  onTap: () => _onCardTap(i),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _pausePage() {
    return AppBackground(
      darkMode: StorageService.getDarkMode(),
      child: Column(
        children: [
          Expanded(
            child: SafeArea(
              bottom: false,
              child: ScrollCenter(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.gold.withValues(alpha: 0.15),
                      ),
                      child: const Icon(Icons.pause_rounded,
                          size: 52, color: AppColors.gold),
                    ),
                    const SizedBox(height: 18),
                    Text('Paused', style: AppTheme.title(size: 28)),
                    const SizedBox(height: 6),
                    Text('Cards are hidden while paused',
                        style: AppTheme.body(size: 13)),
                    const SizedBox(height: 26),
                    Row(
                      children: [
                        Expanded(
                          child: _PauseStat(
                            value: AppConstants.formatTime(_seconds),
                            label: 'Time',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _PauseStat(value: '$_moves', label: 'Moves'),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _PauseStat(
                            value: '$_matched/${_difficulty.pairs}',
                            label: 'Pairs',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          FooterBar(
            stacked: true,
            children: [
              GradientButton(
                text: 'Resume',
                icon: Icons.play_arrow_rounded,
                onPressed: _resume,
              ),
              Row(
                children: [
                  Expanded(
                    child: GhostButton(
                      text: 'Restart',
                      height: 46,
                      icon: Icons.refresh_rounded,
                      onPressed: () => setState(_startNewGame),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GhostButton(
                      text: 'Quit',
                      height: 46,
                      icon: Icons.logout_rounded,
                      onPressed: _confirmExit,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HudChip extends StatelessWidget {
  final String value;
  final String label;

  const _HudChip({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: AppTheme.heading(size: 16)),
          ),
          Text(label, style: AppTheme.body(size: 11)),
        ],
      ),
    );
  }
}

class _PauseStat extends StatelessWidget {
  final String value;
  final String label;

  const _PauseStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: AppTheme.heading(size: 18)),
          ),
          const SizedBox(height: 2),
          Text(label, style: AppTheme.body(size: 11)),
        ],
      ),
    );
  }
}