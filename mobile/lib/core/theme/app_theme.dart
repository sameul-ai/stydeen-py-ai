import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'tokens.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData build(Brightness brightness) {
    final c = brightness == Brightness.dark ? AppColors.dark : AppColors.light;
    final base = brightness == Brightness.dark ? ThemeData.dark() : ThemeData.light();

    return base.copyWith(
      scaffoldBackgroundColor: c.bg,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: c.accent,
        onPrimary: Colors.white,
        secondary: c.accentSoft,
        onSecondary: c.text,
        error: c.danger,
        onError: Colors.white,
        surface: c.surface,
        onSurface: c.text,
      ),
      dividerColor: c.border,
      textTheme: TextTheme(
        displayLarge: GoogleFonts.sourceSerif4(
          fontSize: 34, height: 40 / 34, fontWeight: FontWeight.w500, color: c.text,
        ),
        headlineLarge: GoogleFonts.sourceSerif4(
          fontSize: 28, height: 34 / 28, fontWeight: FontWeight.w500, color: c.text,
        ),
        headlineSmall: GoogleFonts.sourceSerif4(
          fontSize: 22, height: 28 / 22, fontWeight: FontWeight.w500, color: c.text,
        ),
        titleMedium: GoogleFonts.inter(
          fontSize: 18, height: 24 / 18, fontWeight: FontWeight.w600, color: c.text,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: 16, height: 24 / 16, fontWeight: FontWeight.w400, color: c.text,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w400, color: c.text,
        ),
        labelLarge: GoogleFonts.inter(
          fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w500, color: c.text,
        ),
        bodySmall: GoogleFonts.inter(
          fontSize: 12, height: 16 / 12, fontWeight: FontWeight.w400, color: c.text2,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.bg,
        foregroundColor: c.text,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
    );
  }
}
