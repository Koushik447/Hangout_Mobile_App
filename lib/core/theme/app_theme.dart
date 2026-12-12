import 'package:flutter/material.dart';

class AppColors {
  static const Color authenticBlack = Color(0xFF080808);
  static const Color refreshBlack = Color(0xFF121212);
  static const Color concrete = Color(0xFFF2F2F2);
  static const Color lightGray = Color(0xFFD2D2D2);
  static const Color secondaryGray = Color(0xFF555555);
  static const Color darkGray = Color(0xFFAAAAAA);
  static const Color white = Color(0xFFFFFFFF);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      useMaterial3: true,
      
      // Core Colors
      scaffoldBackgroundColor: AppColors.concrete,

      colorScheme: const ColorScheme.light(
        primary: AppColors.authenticBlack,
        onPrimary: AppColors.white,
        secondary: AppColors.secondaryGray,
        onSecondary: AppColors.white,
        surface: AppColors.white,
        onSurface: AppColors.authenticBlack,
        background: AppColors.concrete,
        onBackground: AppColors.authenticBlack,
        error: Colors.red,
        onError: AppColors.white,
      ),

      // Card Theme
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: AppColors.lightGray.withOpacity(0.3),
          ),
        ),
      ),

      // Text Theme
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: AppColors.authenticBlack,
        ),
        headlineMedium: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.authenticBlack,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: AppColors.authenticBlack,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: AppColors.secondaryGray,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          color: AppColors.darkGray,
        ),
      ),

      // Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.authenticBlack,
          foregroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.authenticBlack,
          side: BorderSide(
            color: AppColors.lightGray.withOpacity(0.5),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

      // Input Fields
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        hintStyle: const TextStyle(color: AppColors.darkGray),
        labelStyle: const TextStyle(color: AppColors.secondaryGray),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.lightGray.withOpacity(0.3),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.lightGray.withOpacity(0.3),
          ),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(
            color: AppColors.authenticBlack,
          ),
        ),
      ),

      // Divider
      dividerTheme: DividerThemeData(
        color: AppColors.lightGray.withOpacity(0.4),
        thickness: 1,
      ),

      // AppBar
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.concrete,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppColors.authenticBlack,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: IconThemeData(
          color: AppColors.authenticBlack,
        ),
      ),

      // Icons
      iconTheme: const IconThemeData(
        color: AppColors.secondaryGray,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      
      // Core Colors
      scaffoldBackgroundColor: AppColors.authenticBlack,

      colorScheme: const ColorScheme.dark(
        primary: AppColors.white,
        onPrimary: AppColors.authenticBlack,
        secondary: AppColors.lightGray,
        onSecondary: AppColors.authenticBlack,
        surface: AppColors.refreshBlack,
        onSurface: AppColors.white,
        background: AppColors.authenticBlack,
        onBackground: AppColors.white,
        error: Colors.redAccent,
        onError: AppColors.white,
      ),

      // Card Theme
      cardTheme: CardThemeData(
        color: AppColors.refreshBlack,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: AppColors.secondaryGray.withOpacity(0.3),
          ),
        ),
      ),

      // Text Theme
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: AppColors.white,
        ),
        headlineMedium: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.white,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: AppColors.white,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: AppColors.lightGray,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          color: AppColors.secondaryGray,
        ),
      ),

      // Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.white,
          foregroundColor: AppColors.authenticBlack,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.white,
          side: BorderSide(
            color: AppColors.secondaryGray.withOpacity(0.5),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

      // Input Fields
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.refreshBlack,
        hintStyle: const TextStyle(color: AppColors.secondaryGray),
        labelStyle: const TextStyle(color: AppColors.lightGray),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.secondaryGray.withOpacity(0.3),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.secondaryGray.withOpacity(0.3),
          ),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(
            color: AppColors.white,
          ),
        ),
      ),

      // Divider
      dividerTheme: DividerThemeData(
        color: AppColors.secondaryGray.withOpacity(0.4),
        thickness: 1,
      ),

      // AppBar
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.authenticBlack,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppColors.white,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: IconThemeData(
          color: AppColors.white,
        ),
      ),

      // Icons
      iconTheme: const IconThemeData(
        color: AppColors.lightGray,
      ),
    );
  }
}
