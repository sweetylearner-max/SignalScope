import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const bg = Color(0xFF0A0A0A);
  static const bg1 = Color(0xFF111111);
  static const bg2 = Color(0xFF1A1A1A);
  static const bg3 = Color(0xFF222222);
  static const border = Color(0x0FFFFFFF);
  static const border2 = Color(0x1AFFFFFF);
  static const textPrimary = Color(0xFFEDEDED);
  static const textSecondary = Color(0xFF888888);
  static const textDim = Color(0xFF444444);
  static const blue = Color(0xFF3B82F6);
  static const blueDim = Color(0x1F3B82F6);
  static const green = Color(0xFF22C55E);
  static const greenDim = Color(0x1A22C55E);
  static const red = Color(0xFFEF4444);
  static const redDim = Color(0x1AEF4444);
  static const amber = Color(0xFFF59E0B);
  static const purple = Color(0xFFA78BFA);

  static ThemeData get dark => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(
          primary: blue,
          surface: bg1,
          error: red,
        ),
        textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
        dividerColor: border,
      );
}
