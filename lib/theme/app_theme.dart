import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF2A14B4);
  static const primaryContainer = Color(0xFF4338CA);
  static const secondary = Color(0xFF006398);
  static const softIndigo = Color(0xFFEEF2FF);
  static const surface = Color(0xFFF8FAFC);
  static const onSurface = Color(0xFF1B1B23);
  static const onSurfaceVariant = Color(0xFF464554);
  static const outline = Color(0xFF64748B);
  static const outlineVariant = Color(0xFFCBD5E1);
}

class AppTheme {
  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary)
          .copyWith(primary: AppColors.primary, surface: AppColors.surface),
      scaffoldBackgroundColor: AppColors.surface,
    );

    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );
    final buttonText = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
    );

    return base.copyWith(
      textTheme: base.textTheme,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        hintStyle: TextStyle(
          fontSize: 14,
          color: AppColors.outline,
        ),
        enabledBorder: border(AppColors.outlineVariant),
        focusedBorder: border(AppColors.primary, 2),
        errorBorder: border(Colors.red),
        focusedErrorBorder: border(Colors.red, 2),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(48),
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.outlineVariant),
          minimumSize: const Size.fromHeight(48),
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
    );
  }
}