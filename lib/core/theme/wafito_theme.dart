import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class WafitoColors {
  WafitoColors._();

  static const Color background = Color(0xFF0B0D14);
  static const Color surface = Color(0xFF141824);
  static const Color surfaceLight = Color(0xFF1D2335);
  static const Color primary = Color(0xFFFF4D67);
  static const Color secondary = Color(0xFF7C5CFF);
  static const Color accentGold = Color(0xFFFFC542);
  static const Color textPrimary = Color(0xFFF5F7FA);
  static const Color textSecondary = Color(0xFF9BA3B4);
  static const Color border = Color(0x14FFFFFF);
}

class WafitoTheme {
  WafitoTheme._();

  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: WafitoColors.background,
      colorScheme: const ColorScheme.dark(
        primary: WafitoColors.primary,
        secondary: WafitoColors.secondary,
        surface: WafitoColors.surface,
        onPrimary: Colors.white,
        onSurface: WafitoColors.textPrimary,
      ),
      textTheme: base.textTheme.apply(
        fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
        bodyColor: WafitoColors.textPrimary,
        displayColor: WafitoColors.textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: WafitoColors.textPrimary),
      ),
      cardTheme: CardThemeData(
        color: WafitoColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: WafitoColors.border),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: WafitoColors.surface.withValues(alpha: 0.95),
        indicatorColor: WafitoColors.primary.withValues(alpha: 0.18),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? WafitoColors.primary
                : WafitoColors.textSecondary,
          );
        }),
      ),
    );
  }
}
