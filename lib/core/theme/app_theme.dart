import 'package:flutter/material.dart';

// Defines reusable colours for a consistent application appearance.
class AppColors {
  static const Color primary = Color(0xFF5B4BC4);
  static const Color secondary = Color(0xFF0F766E);
  static const Color background = Color(0xFFF7F7FC);
  static const Color surface = Colors.white;

  // High-contrast colours improve text readability.
  static const Color textPrimary = Color(0xFF1F2937);
  static const Color textSecondary = Color(0xFF475569);

  static const Color error = Color(0xFFB91C1C);

  // Colours used for application navigation.
  static const Color navigationSurface = Color(0xFFE2DCF7);
  static const Color navigationIndicator = Color(0xFFC9BFF0);

  // Warm accent for the decorative welcome icon.
  static const Color welcomeIcon = Color(0xFFD69A26);
}

// Defines the common Material Design theme used throughout MistakeMate.
class AppTheme {
  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,

      // Defines the main colour scheme for Material widgets.
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary).copyWith(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        onSurfaceVariant: AppColors.textSecondary,
        error: AppColors.error,
      ),

      // Maintains a consistent appearance for application bars.
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.navigationSurface,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),

      // Applies reusable styling to input fields.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.all(16),

        hintStyle: const TextStyle(color: AppColors.textSecondary),

        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
        ),

        // Highlights the input field currently selected by the user.
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
      ),

      // Maintains consistent styling for primary action buttons.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
