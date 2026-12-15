import 'package:flutter/material.dart';
import 'package:vault_quest/core/theme/app_colors.dart';
import 'package:vault_quest/core/theme/app_text.dart';

class MyThemes {
  static final lightTheme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: Colors.white,
    colorScheme: const ColorScheme.light(
      primary: AppColors.colorPrime,
      secondary: AppColors.colorBtn,
      surface: Colors.white,
      error: AppColors.colorBtnError,
      // Soft navy outlines instead of the near-black defaults, used by
      // dividers and switch borders.
      outline: Color(0xFF8A93B5),
      outlineVariant: Color(0x1F051D72),
    ),
    dividerTheme: const DividerThemeData(color: Color(0x1F051D72)),
    cardColor: AppColors.colorCard,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.colorPrime,
      foregroundColor: AppColors.colorTextW,
      elevation: 0,
    ),
    primaryColor: AppColors.colorPrime,
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.colorBtn,
      foregroundColor: AppColors.colorTextW,
    ),
    inputDecorationTheme: InputDecorationTheme(
      hintStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
      filled: true,
      fillColor: AppColors.colorCard,
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(
          width: 1,
          color: AppColors.colorPrime.withValues(alpha: 0.25),
        ),
        borderRadius: BorderRadius.circular(12.0),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(width: 1.5, color: AppColors.colorBtn),
        borderRadius: BorderRadius.circular(12.0),
      ),
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        color: AppColors.colorTextW,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        fontFeatures: AppTextStyles.tabular,
      ),
      headlineSmall: TextStyle(
        color: AppColors.colorTextW,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
      bodyMedium: TextStyle(color: AppColors.colorTextB, fontSize: 14),
      bodyLarge: TextStyle(
        color: AppColors.colorTextB,
        fontSize: 17,
        fontWeight: FontWeight.w600,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStateProperty.all<OutlinedBorder>(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
        ),
        backgroundColor: WidgetStateProperty.all<Color>(Colors.transparent),
        foregroundColor: WidgetStateProperty.all<Color>(AppColors.colorTextW),
      ),
    ),
  );

  static final darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.darkScaffold,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.cobaltBright,
      secondary: AppColors.cobaltBright,
      surface: AppColors.darkSurface,
      error: AppColors.colorBtnError,
      outline: AppColors.darkTextMuted,
      outlineVariant: Color(0x1AFFFFFF),
    ),
    dividerTheme: const DividerThemeData(color: Color(0x1AFFFFFF)),
    cardColor: AppColors.darkSurface,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.darkScaffold,
      foregroundColor: AppColors.colorTextW,
      elevation: 0,
    ),
    primaryColor: AppColors.cobaltBright,
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.cobaltBright,
      foregroundColor: AppColors.colorTextW,
    ),
    inputDecorationTheme: InputDecorationTheme(
      hintStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
      filled: true,
      fillColor: AppColors.darkSurface,
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(
          width: 1,
          color: Colors.white.withValues(alpha: 0.16),
        ),
        borderRadius: BorderRadius.circular(12.0),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(width: 1.5, color: AppColors.cobaltBright),
        borderRadius: BorderRadius.circular(12.0),
      ),
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        color: AppColors.colorTextW,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        fontFeatures: AppTextStyles.tabular,
      ),
      headlineSmall: TextStyle(
        color: AppColors.colorTextW,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
      bodyMedium: TextStyle(color: AppColors.darkTextBody, fontSize: 14),
      bodyLarge: TextStyle(
        color: AppColors.colorTextW,
        fontSize: 17,
        fontWeight: FontWeight.w600,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStateProperty.all<OutlinedBorder>(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
        ),
        backgroundColor: WidgetStateProperty.all<Color>(AppColors.colorBtn),
        foregroundColor: WidgetStateProperty.all<Color>(Colors.white),
      ),
    ),
  );
}
