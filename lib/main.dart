import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'services/storage_service.dart';
import 'theme/app_theme.dart';
import 'utils/constants.dart';
import 'utils/sound_manager.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/difficulty_screen.dart';
import 'screens/level_details_screen.dart';
import 'screens/game_screen.dart';
import 'screens/instructions_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/statistics_screen.dart';
import 'screens/result_screen.dart';
import 'screens/name_entry_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await StorageService.init();
  await SoundManager.init();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      SoundManager.onAppResumed();
    } else if (state == AppLifecycleState.paused) {
      SoundManager.onAppPaused();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      // - Keeps text readable when the phone's font size is very large.
      // - Keeps the app phone-width (centered) on wide screens.
      // - Starts the background music on the first tap anywhere, because
      //   browsers and some phones block music before the first touch.
      builder: (context, child) {
        final scale = MediaQuery.textScalerOf(context).clamp(
          minScaleFactor: 0.9,
          maxScaleFactor: 1.15,
        );
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: scale),
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: (_) => SoundManager.startMusic(),
            child: ColoredBox(
              color: const Color(0xFF100D26),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: child!,
                ),
              ),
            ),
          ),
        );
      },
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/enter-name': (context) => const NameEntryScreen(),
        '/': (context) => const HomeScreen(),
        '/difficulty': (context) => const DifficultyScreen(),
        '/level-details': (context) => const LevelDetailsScreen(),
        '/game': (context) => const GameScreen(),
        '/instructions': (context) => const InstructionsScreen(),
        '/settings': (context) => const SettingsScreen(),
        '/statistics': (context) => const StatisticsScreen(),
        '/result': (context) => const ResultScreen(),
      },
    );
  }
}