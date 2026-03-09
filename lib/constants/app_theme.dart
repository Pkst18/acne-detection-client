import 'package:flutter/material.dart';
import 'app_constants.dart';

class AppTheme {
  /// Light theme configuration
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primaryStart,
      brightness: Brightness.light,
    ),
    fontFamily: 'Roboto',
    
    // App Bar Theme
    appBarTheme: const AppBarTheme(
      elevation: 0,
      centerTitle: true,
      backgroundColor: AppColors.backgroundLight,
    ),
    
    // Button Themes
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.lg,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppBorders.md),
        ),
      ),
    ),
    
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.lg,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppBorders.md),
        ),
      ),
    ),
    
    // Text Themes
    textTheme: const TextTheme(
      displayLarge: TextStyle(
        fontSize: AppFontSizes.xxxl,
        fontWeight: AppFontWeights.black,
      ),
      displayMedium: TextStyle(
        fontSize: AppFontSizes.xxl,
        fontWeight: AppFontWeights.extrabold,
      ),
      headlineMedium: TextStyle(
        fontSize: AppFontSizes.xl,
        fontWeight: AppFontWeights.bold,
      ),
      titleLarge: TextStyle(
        fontSize: AppFontSizes.lg,
        fontWeight: AppFontWeights.semibold,
      ),
      bodyLarge: TextStyle(
        fontSize: AppFontSizes.lg,
        fontWeight: AppFontWeights.normal,
      ),
      bodyMedium: TextStyle(
        fontSize: AppFontSizes.md,
        fontWeight: AppFontWeights.normal,
      ),
      labelLarge: TextStyle(
        fontSize: AppFontSizes.md,
        fontWeight: AppFontWeights.semibold,
      ),
    ),
    
    // Input Decoration Theme
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppBorders.sm),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppBorders.sm),
        borderSide: const BorderSide(color: Colors.grey),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppBorders.sm),
        borderSide: const BorderSide(
          color: AppColors.primaryStart,
          width: 2,
        ),
      ),
    ),
    
    // Card Theme
    cardTheme: CardThemeData(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppBorders.lg),
      ),
    ),
    
    // Scaffold Background
    scaffoldBackgroundColor: AppColors.backgroundLight,
  );

  /// Dark theme configuration (for future implementation)
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primaryStart,
      brightness: Brightness.dark,
    ),
    fontFamily: 'Roboto',
    scaffoldBackgroundColor: const Color(0xFF121212),
  );
}
