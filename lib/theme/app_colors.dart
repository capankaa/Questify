import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Core Questify Splash Palette
  static const Color violet = Color(0xFF6941E2);
  static const Color blue = Color(0xFF366BE5);
  static const Color aqua = Color(0xFF04D6D3);
  static const Color aquaSoft = Color(0xFFDFFBF9);
  static const Color berry = Color(0xFF9F1239);

  static const LinearGradient skyGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: [0.0, 0.45, 1.0],
    colors: [violet, blue, aqua],
  );

  // Neutral surfaces & crisp sky-tinted borders
  static const Color background = Color(0xFFF2F7FF);
  static const Color card = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFC7D8FC);
  static const Color borderSubtle = Color(0xFFDDE7FA);

  // Mapped semantic tokens (used across all screens)
  static const Color indigo = violet;
  static const Color indigoSoft = Color(0xFFEFEAFF);
  static const Color indigoDark = Color(0xFF2F1B7A);

  static const Color gold = Color(0xFFF5B700);
  static const Color goldSoft = Color(0xFFFFF7CC);

  static const Color redSoft = Color(0xFFFFE4EC);
  static const Color redText = Color(0xFFBE123C);

  static const Color greenSoft = Color(0xFFDCFCE7);
  static const Color greenText = Color(0xFF16A34A);

  static const Color textPrimary = Color(0xFF171F3A);
  static const Color textSecondary = Color(0xFF465375);
  static const Color textMuted = Color(0xFF8A98B8);
}

class AppTheme {
  static ThemeData light() {
    final baseTheme = ThemeData.light(useMaterial3: true);
    return baseTheme.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.violet,
        primary: AppColors.violet,
        secondary: AppColors.blue,
        tertiary: AppColors.aqua,
        surface: AppColors.card,
      ),
      textTheme: baseTheme.textTheme.apply(
        fontFamily: GoogleFonts.poppins().fontFamily,
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.card,
        foregroundColor: AppColors.indigoDark,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: GoogleFonts.jomhuria(
          fontSize: 32,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.6,
          color: AppColors.indigoDark,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.card,
        indicatorColor: AppColors.indigoSoft,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return GoogleFonts.poppins(
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: isSelected ? AppColors.violet : AppColors.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? AppColors.violet : AppColors.textSecondary,
          );
        }),
      ),
    );
  }

  static TextStyle displayHeading({
    double fontSize = 20,
    FontWeight fontWeight = FontWeight.w400,
    Color color = AppColors.indigoDark,
  }) {
    return GoogleFonts.jomhuria(
      fontSize: fontSize * 1.48,
      fontWeight: FontWeight.w400,
      color: color,
      letterSpacing: 0.5,
      height: 0.94,
    );
  }

  static TextStyle spaceGrotesk({
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w700,
    Color color = AppColors.textPrimary,
  }) {
    return GoogleFonts.poppins(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: 0.1,
    );
  }

  /// Claymorphic double-shadow card decoration synced to Questify sky palette
  static BoxDecoration clayCard({
    Color color = AppColors.card,
    Color borderColor = AppColors.borderSubtle,
    Color lipColor = const Color(0xFFC5D5F5),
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
          color: AppColors.violet.withValues(alpha: 0.08),
          offset: const Offset(0, 10),
          blurRadius: 20,
        ),
      ],
    );
  }
}
