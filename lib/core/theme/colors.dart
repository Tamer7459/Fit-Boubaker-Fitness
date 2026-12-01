import 'package:flutter/material.dart';

/// Fit-Boubaker palette.
///
/// Light mode: fresh mint / teal with coral accents.
/// Dark mode: midnight navy with violet / blue and a warm coral accent.
class AppColors {
  // ---- Brand (light) --------------------------------------------------
  static const primary = Color(0xFF0FA98C);
  static const primaryDark = Color(0xFF087A67);
  static const mint = Color(0xFF5BD9B7);
  static const mintSoft = Color(0xFFD9F5EC);

  /// Legacy alias kept so existing widgets keep working.
  static const cyan = Color(0xFF22C7B8);

  static const accent = Color(0xFFFF7A5C);
  static const accentSoft = Color(0xFFFFE4DC);
  static const coral = accent;

  // ---- Brand (dark / midnight) ---------------------------------------
  static const darkPrimary = Color(0xFF7C8CFF);
  static const darkPrimaryDeep = Color(0xFF4F46E5);
  static const darkMint = Color(0xFF5EEAD4);
  static const darkCyan = Color(0xFF22D3EE);
  static const darkAccent = Color(0xFFFF9A7A);

  // ---- Light surfaces -------------------------------------------------
  static const bg = Color(0xFFF2F8F5);
  static const bgTop = Color(0xFFE7F6EF);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceSoft = Color(0xFFF7FBF9);

  // ---- Dark surfaces (midnight navy) ---------------------------------
  static const ink = Color(0xFF080D1A);
  static const darkTop = Color(0xFF101A33);
  static const card = Color(0xFF121A2E);
  static const cardHigh = Color(0xFF1A2440);

  static const border = Color(0xFFE4EFEA);
  static const borderDark = Color(0xFF27324F);

  // ---- Semantic -------------------------------------------------------
  static const success = Color(0xFF12B76A);
  static const warning = Color(0xFFF79009);
  static const danger = Color(0xFFF04438);

  // ---- Text -----------------------------------------------------------
  static const textHigh = Color(0xFF10201C);
  static const textMid = Color(0xFF7A8AA8);
  static const textLow = Color(0xFFA3B1C7);

  // ---- Gradients (light) ---------------------------------------------
  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF11B592), Color(0xFF34D3AE)],
  );

  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF087A67), Color(0xFF0FA98C), Color(0xFF3ED4B2)],
  );

  static const accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF7A5C), Color(0xFFFFA36C)],
  );

  static const softGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFEAF8F2), Color(0xFFF2F8F5)],
  );

  // ---- Gradients (dark) ----------------------------------------------
  static const darkBrandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6D5DF6), Color(0xFF4F8CFF)],
  );

  static const darkHeroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF312E81), Color(0xFF4F46E5), Color(0xFF3B82F6)],
  );

  static const darkAccentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF8A65), Color(0xFFFFB37A)],
  );
}

/// Theme-aware brand helpers.
class Brand {
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color primary(BuildContext context) =>
      isDark(context) ? AppColors.darkPrimary : AppColors.primary;

  static Color accent(BuildContext context) =>
      isDark(context) ? AppColors.darkAccent : AppColors.accent;

  static Color mint(BuildContext context) =>
      isDark(context) ? AppColors.darkMint : AppColors.mint;

  static LinearGradient gradient(BuildContext context) =>
      isDark(context) ? AppColors.darkBrandGradient : AppColors.brandGradient;

  static LinearGradient hero(BuildContext context) =>
      isDark(context) ? AppColors.darkHeroGradient : AppColors.heroGradient;

  static LinearGradient accentGradient(BuildContext context) =>
      isDark(context) ? AppColors.darkAccentGradient : AppColors.accentGradient;
}
