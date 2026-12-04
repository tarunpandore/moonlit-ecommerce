import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MoonLitTheme {
  static const Color canvas = Color(0xFFEEEBE9); // original bgColor
  static const Color surface = Color(0xFFF5F5F5); // original kcontentColor
  static const Color card = Color(0xFFFFFFFF);
  static const Color primary = Color(0xFFA3907F); // original kprimaryColor
  static const Color bronze = Color(0xFF745946); // original sliderColor
  static const Color ink = Color(0xFF494952); // original titleColor
  static const Color button = Color(0xFF353442); // original buttonColor
  static const Color muted = Color(0xFF767370);
  static const Color border = Color(0xFFE0DBD6);

  // Kept as aliases for existing references
  static const Color glowAmber = bronze;
  static const Color obsidian = button;

  static ThemeData light() {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: canvas,
      colorScheme: const ColorScheme.light(
        primary: button,
        secondary: bronze,
        surface: surface,
        onPrimary: Colors.white,
        onSurface: ink,
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
        bodyColor: ink,
        displayColor: ink,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: canvas,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: button,
        side: const BorderSide(color: border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}
