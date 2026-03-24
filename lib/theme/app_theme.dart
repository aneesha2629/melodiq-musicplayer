// lib/theme/app_theme.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // ═══ PRIMARY PALETTE: WHITE + PINK + BLUE ═══
  static const Color white        = Color(0xFFFFFFFF);
  static const Color whiteOff     = Color(0xFFF8F9FF);
  static const Color whiteSoft    = Color(0xFFEEF2FF);

  static const Color pink         = Color(0xFFFF2D7A);
  static const Color pinkLight    = Color(0xFFFF6BA8);
  static const Color pinkPale     = Color(0xFFFFE0EE);
  static const Color pinkAccent   = Color(0xFFFF4D94);

  static const Color blue         = Color(0xFF1565FF);
  static const Color blueLight    = Color(0xFF4D8EFF);
  static const Color bluePale     = Color(0xFFE0EAFF);
  static const Color blueDark     = Color(0xFF0A3FCC);

  static const Color surface      = Color(0xFFFFFFFF);
  static const Color surfaceCard  = Color(0xFFF5F7FF);
  static const Color surfaceDeep  = Color(0xFFECEFFF);

  static const Color textDark     = Color(0xFF0A1240);
  static const Color textMid      = Color(0xFF3D4C7A);
  static const Color textLight    = Color(0xFF8A96C0);
  static const Color textFaint    = Color(0xFFB8C0DC);

  static const Color border       = Color(0xFFE0E5F5);
  static const Color shadow       = Color(0x1A1565FF);

  // Gradients
  static const LinearGradient primaryGrad = LinearGradient(
    colors: [blue, pink],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient bgGrad = LinearGradient(
    colors: [Color(0xFFF0F4FF), Color(0xFFFFF0F7), Color(0xFFFFFFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGrad = LinearGradient(
    colors: [white, Color(0xFFF5F8FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static List<List<Color>> songGradients = [
    [Color(0xFF1565FF), Color(0xFFFF2D7A)],
    [Color(0xFFFF2D7A), Color(0xFFFF8C42)],
    [Color(0xFF6C3AFF), Color(0xFF1565FF)],
    [Color(0xFF1565FF), Color(0xFF00C9C8)],
    [Color(0xFFFF2D7A), Color(0xFF9B27AF)],
    [Color(0xFF0A3FCC), Color(0xFF4D8EFF)],
    [Color(0xFFFF4D94), Color(0xFFFF2D7A)],
    [Color(0xFF00A3CC), Color(0xFF1565FF)],
  ];
}

class AppTheme {
  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.light(
      primary:   AppColors.blue,
      secondary: AppColors.pink,
      surface:   AppColors.white,
      onPrimary: AppColors.white,
      onSecondary: AppColors.white,
      onSurface: AppColors.textDark,
    ),
    textTheme: GoogleFonts.nunitoTextTheme().copyWith(
      displayLarge: GoogleFonts.nunito(
        fontSize: 32, fontWeight: FontWeight.w900, color: AppColors.textDark,
      ),
      displayMedium: GoogleFonts.nunito(
        fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textDark,
      ),
      titleLarge: GoogleFonts.nunito(
        fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textDark,
      ),
      titleMedium: GoogleFonts.nunito(
        fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textDark,
      ),
      bodyMedium: GoogleFonts.outfit(
        fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textMid,
      ),
      bodySmall: GoogleFonts.outfit(
        fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.textLight,
      ),
    ),
    scaffoldBackgroundColor: AppColors.whiteOff,
    cardTheme: const CardThemeData(
      elevation: 0,
      color: AppColors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
    ),
  );
}
