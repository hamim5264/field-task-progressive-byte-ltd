import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.dark,
      primaryColor: AppColors.theme,
      fontFamily: 'Inter',
      colorScheme: const ColorScheme.dark(
        primary: AppColors.theme,
        secondary: AppColors.theme,
        surface: AppColors.darkCard,
        error: AppColors.error,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.dark,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Inter',
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColors.darkText,
        ),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontFamily: 'Inter',
          color: AppColors.darkText,
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'Inter',
          color: AppColors.darkText,
          fontWeight: FontWeight.bold,
        ),
        titleLarge: TextStyle(
          fontFamily: 'Inter',
          color: AppColors.darkText,
          fontWeight: FontWeight.bold,
        ),
        bodyLarge: TextStyle(fontFamily: 'Inter', color: AppColors.darkText),
        bodyMedium: TextStyle(
          fontFamily: 'Inter',
          color: AppColors.darkTextSecondary,
        ),
      ),
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.light,
      primaryColor: AppColors.theme,
      fontFamily: 'Inter',
      colorScheme: const ColorScheme.light(
        primary: AppColors.theme,
        secondary: AppColors.theme,
        surface: AppColors.lightCard,
        error: AppColors.error,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.light,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Inter',
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColors.lightText,
        ),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontFamily: 'Inter',
          color: AppColors.lightText,
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'Inter',
          color: AppColors.lightText,
          fontWeight: FontWeight.bold,
        ),
        titleLarge: TextStyle(
          fontFamily: 'Inter',
          color: AppColors.lightText,
          fontWeight: FontWeight.bold,
        ),
        bodyLarge: TextStyle(fontFamily: 'Inter', color: AppColors.lightText),
        bodyMedium: TextStyle(
          fontFamily: 'Inter',
          color: AppColors.lightTextSecondary,
        ),
      ),
    );
  }
}
