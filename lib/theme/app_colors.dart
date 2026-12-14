import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color background = Color(0xFFF3F6FF);
  static const Color card = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFC7D2FE);
  static const Color borderSubtle = Color(0xFFE2E8F0);

  static const Color indigo = Color(0xFF4F46E5);
  static const Color indigoSoft = Color(0xFFEEF2FF);
  static const Color indigoDark = Color(0xFF312E81);

  static const Color gold = Color(0xFFF59E0B);
  static const Color goldSoft = Color(0xFFFEF3C7);

  static const Color redSoft = Color(0xFFFEE2E2);
  static const Color redText = Color(0xFFDC2626);

  static const Color greenSoft = Color(0xFFDCFCE7);
  static const Color greenText = Color(0xFF16A34A);

  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF94A3B8);
}

class AppTheme {
  static ThemeData light() {
    final baseTheme = ThemeData.light(useMaterial3: true);
    return baseTheme.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.indigo,
        primary: AppColors.indigo,
        surface: AppColors.card,
      ),
      textTheme: baseTheme.textTheme.apply(
        fontFamily: GoogleFonts.nunito().fontFamily,
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.card,
        foregroundColor: AppColors.indigoDark,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: GoogleFonts.outfit(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.indigoDark,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.card,
        indicatorColor: AppColors.indigoSoft,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return GoogleFonts.nunito(
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? AppColors.indigo : AppColors.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? AppColors.indigo : AppColors.textSecondary,
          );
        }),
      ),
    );
  }

  static TextStyle displayHeading({
    double fontSize = 20,
    FontWeight fontWeight = FontWeight.w700,
    Color color = AppColors.indigoDark,
  }) {
    return GoogleFonts.outfit(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: 1.2,
    );
  }

  static TextStyle spaceGrotesk({
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w700,
    Color color = AppColors.textPrimary,
  }) {
    return GoogleFonts.outfit(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: 0.3,
    );
  }

  /// Claymorphic double-shadow card decoration (UI/UX Pro Max)
  static BoxDecoration clayCard({
    Color color = AppColors.card,
    Color borderColor = AppColors.borderSubtle,
    Color lipColor = const Color(0xFFCBD5E1),
    double radius = 20,
    double borderWidth = 1.5,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor, width: borderWidth),
      boxShadow: [
        BoxShadow(
          color: lipColor,
          offset: const Offset(0, 4),
          blurRadius: 0,
        ),
        BoxShadow(
          color: AppColors.indigo.withValues(alpha: 0.06),
          offset: const Offset(0, 10),
          blurRadius: 20,
        ),
      ],
    );
  }
}
