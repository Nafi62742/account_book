import 'package:flutter/material.dart';

/// Centralized color palette, semantic accents, and gradients for VaultQuest.
/// Preserves the signature Royal Navy & Cobalt Gradient light-first identity
/// alongside a cohesive Deep Navy & Amber dark counterpart.
class AppColors {
  AppColors._();

  // --- Brand & Signature Palette (Legacy-compatible names preserved) ---
  static const Color colorPrime = Color(0xFF051D72);
  static const Color colorBtn = Color(0xFF2B4AB5);
  static const Color colorBtnError = Color(0xFFC52736);
  static const Color colorBtnInside = Color(0xFF5D70B2);
  static const Color colorCard = Color(0xFFF3F5F7);
  static const Color colorTextW = Color(0xFFFFFFFF);
  static const Color colorTextB = Color(0xFF0C1353);
  static const Color snackBarGood = Colors.teal;
  static const Color snackBarBad = Color(0xFF70201A);
  static const Color appbarLight = Color(0xFF3D5FD4);
  static const Color blackAccent = Colors.amber;

  // --- Extended Brand & Semantic Tokens ---
  static const Color cobaltBright = Color(0xFF4567E1);
  static const Color successDark = Color(0xFF0D9488);
  static const Color vaultGold = Color(0xFFF59E0B);
  static const Color vaultGoldBright = Color(0xFFFBBF24);
  static const Color vaultGoldDark = Color(0xFFD97706);
  static const Color vaultGoldSoft = Color(0xFFFDE68A);
  static const Color incomeMint = Color(0xFF6EE7B7);
  static const Color spendRose = Color(0xFFFCA5A5);

  // --- Dark Theme Tokens ---
  static const Color darkScaffold = Color(0xFF0A1128);
  static const Color darkSurface = Color(0xFF131D3B);
  static const Color darkTextBody = Color(0xFFD6DFF5);
  static const Color darkTextMuted = Color(0xFFA6B4D6);
  static const Color darkNavInactive = Color(0xFF8B9AC0);

  // --- Gradients ---
  static const List<Color> primaryGradientColors = [colorPrime, cobaltBright];

  static const List<Color> buttonGradientColors = [colorPrime, appbarLight];

  static const List<Color> vaultSaveGradientColors = [
    snackBarGood,
    successDark,
  ];

  static const List<Color> goldGradientColors = [vaultGold, vaultGoldDark];

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: primaryGradientColors,
  );

  static const LinearGradient buttonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: buttonGradientColors,
  );

  static const LinearGradient vaultSaveGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: vaultSaveGradientColors,
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: goldGradientColors,
  );

  // --- Chart Palette ---
  static const List<Color> chartPalette = [
    colorBtn,
    vaultGold,
    successDark,
    colorBtnError,
    Color(0xFF6366F1),
    Color(0xFFE17055),
    Color(0xFF0984E3),
    Color(0xFF10B981),
  ];

  // --- Context-Aware Helpers ---
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color surfaceCard(BuildContext context) =>
      isDark(context) ? darkSurface : colorCard;

  static Color primaryInk(BuildContext context) =>
      isDark(context) ? colorTextW : colorTextB;

  static Color subtleInk(BuildContext context) =>
      isDark(context) ? darkTextMuted : colorTextB.withValues(alpha: 0.65);

  static Color navBarBackground(BuildContext context) =>
      isDark(context) ? darkSurface : Colors.white;

  static Color navInactive(BuildContext context) =>
      isDark(context) ? darkNavInactive : colorTextB.withValues(alpha: 0.48);

  /// Accent for selected tabs, icons and links: cobalt in both modes, so
  /// blue screens never pick up an orange highlight.
  static Color activeAccent(BuildContext context) =>
      isDark(context) ? cobaltBright : colorBtn;

  static Color borderSubtle(BuildContext context) => isDark(context)
      ? Colors.white.withValues(alpha: 0.10)
      : colorPrime.withValues(alpha: 0.12);

  static Color typeColor(int? datatype) {
    if (datatype == 2) return snackBarGood;
    if (datatype == 0) return colorBtn;
    return colorBtnError;
  }
}
