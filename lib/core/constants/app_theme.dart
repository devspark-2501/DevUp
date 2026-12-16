import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryPurple = Color(0xFF7E42F5);
  static const Color lavenderTop = Color(0xFFD5B8FF);
  static const Color lavenderFade = Color(0xFFF6F0FF);
  static const Color backgroundWhite = Color(0xFFFAFAFC);
  static const Color borderGrey = Color(0xFFCCCCCC);
  static const Color hintGrey = Color(0xFF9E9E9E);
  static const Color textDark = Color(0xFF141414);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: backgroundWhite,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryPurple,
        surface: backgroundWhite,
      ),
      fontFamily: 'SF Pro Display',
    );
  }
}