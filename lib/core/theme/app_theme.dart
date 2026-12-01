import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    final base = ThemeData.light(useMaterial3: true).textTheme;
    final plusJakartaTextTheme = TextTheme(
      displayLarge: GoogleFonts.plusJakartaSans(textStyle: base.displayLarge),
      displayMedium: GoogleFonts.plusJakartaSans(textStyle: base.displayMedium),
      displaySmall: GoogleFonts.plusJakartaSans(textStyle: base.displaySmall),
      headlineLarge: GoogleFonts.plusJakartaSans(textStyle: base.headlineLarge),
      headlineMedium: GoogleFonts.plusJakartaSans(textStyle: base.headlineMedium),
      headlineSmall: GoogleFonts.plusJakartaSans(textStyle: base.headlineSmall),
      titleLarge: GoogleFonts.plusJakartaSans(textStyle: base.titleLarge),
      titleMedium: GoogleFonts.plusJakartaSans(textStyle: base.titleMedium),
      titleSmall: GoogleFonts.plusJakartaSans(textStyle: base.titleSmall),
      bodyLarge: GoogleFonts.plusJakartaSans(textStyle: base.bodyLarge),
      bodyMedium: GoogleFonts.plusJakartaSans(textStyle: base.bodyMedium),
      bodySmall: GoogleFonts.plusJakartaSans(textStyle: base.bodySmall),
      labelLarge: GoogleFonts.plusJakartaSans(textStyle: base.labelLarge),
      labelMedium: GoogleFonts.plusJakartaSans(textStyle: base.labelMedium),
      labelSmall: GoogleFonts.plusJakartaSans(textStyle: base.labelSmall),
    ).apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.background,
      textTheme: plusJakartaTextTheme,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.primaryLight,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        error: AppColors.danger,
        primaryContainer: AppColors.primaryFill,
        onPrimaryContainer: AppColors.primaryDark,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.headerNavy,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceVariant,
        hintStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13.5,
          color: AppColors.textSecondary.withValues(alpha: 0.65),
          fontWeight: FontWeight.w400,
        ),
        errorStyle: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          color: AppColors.danger,
          fontWeight: FontWeight.w600,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border, width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.danger, width: 2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.55),
          disabledForegroundColor: Colors.white.withValues(alpha: 0.85),
          minimumSize: const Size(double.infinity, 50),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
    );
  }

  static ThemeData get darkTheme => lightTheme;
}
