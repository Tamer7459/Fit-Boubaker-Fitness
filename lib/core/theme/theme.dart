import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';

class AppTheme {
  static TextTheme _text(bool arabic, TextTheme base, Color on) {
    final t = arabic
        ? GoogleFonts.tajawalTextTheme(base)
        : GoogleFonts.soraTextTheme(base);
    return t.apply(bodyColor: on, displayColor: on);
  }

  static ThemeData dark({required bool arabic}) {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.ink,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.darkPrimary,
        secondary: AppColors.darkAccent,
        surface: AppColors.card,
        error: AppColors.danger,
        onPrimary: Colors.white,
        onSurface: Colors.white,
        outline: AppColors.borderDark,
      ),
      textTheme: _text(arabic, base.textTheme, Colors.white),
      cardColor: AppColors.card,
      dividerColor: AppColors.borderDark,
      inputDecorationTheme: _inputs(
        AppColors.cardHigh,
        AppColors.borderDark,
        Colors.white,
        AppColors.darkPrimary,
      ),
      filledButtonTheme: _filled(AppColors.darkPrimary, Colors.white),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        foregroundColor: Colors.white,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.cardHigh,
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      chipTheme: _chips(
          AppColors.cardHigh, AppColors.borderDark, AppColors.darkPrimary),
    );
  }

  static ThemeData light({required bool arabic}) {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.surface,
        error: AppColors.danger,
        onPrimary: Colors.white,
        onSurface: AppColors.textHigh,
        outline: AppColors.border,
      ),
      textTheme: _text(arabic, base.textTheme, AppColors.textHigh),
      cardColor: AppColors.surface,
      dividerColor: AppColors.border,
      inputDecorationTheme: _inputs(
        AppColors.surface,
        AppColors.border,
        AppColors.textHigh,
        AppColors.primary,
      ),
      filledButtonTheme: _filled(AppColors.primary, Colors.white),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        foregroundColor: AppColors.textHigh,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.textHigh,
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      chipTheme: _chips(AppColors.surface, AppColors.border, AppColors.primary),
    );
  }

  static InputDecorationTheme _inputs(
      Color fill, Color border, Color text, Color focus) {
    OutlineInputBorder b(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: c, width: w),
        );
    return InputDecorationTheme(
      filled: true,
      fillColor: fill,
      hintStyle: TextStyle(color: text.withValues(alpha: .38)),
      labelStyle: TextStyle(color: text.withValues(alpha: .65)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: b(border),
      enabledBorder: b(border),
      focusedBorder: b(focus, 1.6),
    );
  }

  static FilledButtonThemeData _filled(Color bg, Color fg) =>
      FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          minimumSize: const Size.fromHeight(54),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
      );

  static ChipThemeData _chips(Color bg, Color border, Color selected) =>
      ChipThemeData(
        backgroundColor: bg,
        selectedColor: selected,
        side: BorderSide(color: border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        labelStyle: const TextStyle(fontWeight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      );
}
