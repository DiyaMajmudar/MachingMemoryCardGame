import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // ---- Flat page backgrounds ----
  static const background = Color(0xFF1C1740);
  static const backgroundDark = Color(0xFF100D26);

  // ---- Accents ----
  static const gold = Color(0xFFFFD166);
  static const goldDark = Color(0xFFFFB020);
  static const pink = Color(0xFFFF6B9D);
  static const pinkDark = Color(0xFFE8407B);
  static const teal = Color(0xFF4EE6B0);
  static const tealDark = Color(0xFF1BAE83);
  static const cardBackStart = Color(0xFF8C6CF0);
  static const cardBackEnd = Color(0xFF5236C4);

  // ---- Text and surfaces ----
  static const onGold = Color(0xFF2A2357);
  static const textMuted = Color(0xFFB9B3E6);
  static const surface = Color(0x12FFFFFF); // white ~7%
  static const border = Color(0x26FFFFFF); // white 15%

  // ---- Old names (kept so pages not yet redesigned still compile) ----
  static const bg1 = Color(0xFF2A2357);
  static const bg2 = Color(0xFF4F3FBF);
  static const bg3 = Color(0xFF7A5CE0);
  static const darkBg1 = Color(0xFF15122B);
  static const darkBg2 = Color(0xFF241D4E);

  // ---- Avatar colours (the player picks one) ----
  static const List<Color> avatarColors = [gold, teal, pink, cardBackStart];
  static Color avatarAt(int index) => avatarColors[index % avatarColors.length];
}

class AppTheme {
  static ThemeData get theme {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.cardBackEnd,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: AppColors.background,
    );
    return base.copyWith(textTheme: GoogleFonts.poppinsTextTheme(base.textTheme));
  }

  static TextStyle title({double size = 32}) => GoogleFonts.poppins(
    fontSize: size,
    fontWeight: FontWeight.w700,
    color: Colors.white,
    letterSpacing: 0.2,
  );

  static TextStyle heading({double size = 20}) => GoogleFonts.poppins(
    fontSize: size,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  static TextStyle body({double size = 14, Color color = AppColors.textMuted}) =>
      GoogleFonts.poppins(
        fontSize: size,
        fontWeight: FontWeight.w500,
        color: color,
      );
}