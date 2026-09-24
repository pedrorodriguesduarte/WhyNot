import 'package:flutter/material.dart';
import 'package:why_not/core/theme/app_colors.dart';

ThemeData buildAppTheme() {
  const text = TextTheme(
    displayLarge: TextStyle(fontWeight: FontWeight.w700, fontSize: 34, height: 1.15, letterSpacing: 0),
    headlineMedium: TextStyle(fontWeight: FontWeight.w700, fontSize: 28, height: 1.15, letterSpacing: 0),
    titleLarge: TextStyle(fontWeight: FontWeight.w700, fontSize: 22, height: 1.2, letterSpacing: 0),
    titleMedium: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, height: 1.25, letterSpacing: 0),
    bodyLarge: TextStyle(fontWeight: FontWeight.w500, fontSize: 16, height: 1.35, letterSpacing: 0),
    bodyMedium: TextStyle(fontWeight: FontWeight.w500, fontSize: 14, height: 1.35, letterSpacing: 0),
    labelLarge: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, height: 1.2, letterSpacing: 0),
    labelSmall: TextStyle(fontWeight: FontWeight.w600, fontSize: 11, height: 1.2, letterSpacing: 0),
  );

  final colored = text.apply(bodyColor: AppColors.white, displayColor: AppColors.white);

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,
    fontFamily: 'Roboto',
    colorScheme: const ColorScheme.dark(
      surface: AppColors.background,
      primary: AppColors.accent,
      onPrimary: AppColors.background,
      secondary: AppColors.white,
      error: AppColors.danger,
    ),
    splashFactory: InkRipple.splashFactory,
    textTheme: colored,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: colored.titleMedium,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      hintStyle: colored.bodyMedium?.copyWith(color: AppColors.muted),
      labelStyle: colored.bodyMedium?.copyWith(color: AppColors.muted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: AppColors.line)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: AppColors.line)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: AppColors.accent)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: AppColors.danger)),
    ),
    dividerColor: AppColors.line,
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.accent,
      side: const BorderSide(color: AppColors.line),
      labelStyle: colored.labelLarge?.copyWith(fontWeight: FontWeight.w600),
    ),
  );
}
