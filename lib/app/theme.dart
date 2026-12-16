import 'package:flutter/material.dart';

class AppColors {
  static const tealPrimary = Color(0xFF089182);
  static const softAqua = Color(0xFFE6F6FA);
  static const deepNavy = Color(0xFF0F2530);
  static const alertRed = Color(0xFFE5484D);
}

class AppTheme {
  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: AppColors.tealPrimary,
        onPrimary: Colors.white,
        secondaryContainer: AppColors.softAqua,
        onSecondaryContainer: AppColors.deepNavy,
        surface: Colors.white,
        onSurface: AppColors.deepNavy,
        error: AppColors.alertRed,
        onError: Colors.white,
      ),
      scaffoldBackgroundColor: Colors.white,
    );
  }

  static ThemeData darkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.tealPrimary,
        onPrimary: Colors.white,
        secondaryContainer: Color(0xFF153442),
        onSecondaryContainer: AppColors.softAqua,
        surface: AppColors.deepNavy,
        onSurface: Color(0xFFF1F7F9),
        error: AppColors.alertRed,
        onError: Colors.white,
      ),
      scaffoldBackgroundColor: AppColors.deepNavy,
    );
  }
}
