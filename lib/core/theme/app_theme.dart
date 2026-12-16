import 'package:flutter/material.dart';

/// Figma 디자인 파일(UE v4.0 Mobile App UI)과 1:1 매칭되는 디자인 토큰
class UeColors {
  static const primary = Color(0xFF2563EB);
  static const primaryDark = Color(0xFF1D4ED8);
  static const primaryLight = Color(0xFFEFF6FF);
  static const primaryBorder = Color(0xFFBFDBFE);

  static const accent = Color(0xFF7C3AED);
  static const accentDark = Color(0xFF5B21B6);
  static const accentLight = Color(0xFFF5F3FF);
  static const accentBorder = Color(0xFFDDD6FE);

  static const success = Color(0xFF059669);
  static const successLight = Color(0xFFECFDF5);

  static const warning = Color(0xFFD97706);
  static const warningText = Color(0xFFB45309);
  static const warningLight = Color(0xFFFEF3C7);

  static const danger = Color(0xFFDC2626);
  static const dangerBorder = Color(0xFFFECACA);

  static const bgApp = Color(0xFFF8FAFC);
  static const grayBg = Color(0xFFF1F5F9);
  static const white = Color(0xFFFFFFFF);
  static const border = Color(0xFFE2E8F0);

  static const textMain = Color(0xFF0F172A);
  static const textSub = Color(0xFF475569);
  static const textMuted = Color(0xFF94A3B8);
}

ThemeData buildUeTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: UeColors.bgApp,
    colorScheme: ColorScheme.fromSeed(
      seedColor: UeColors.primary,
      primary: UeColors.primary,
      secondary: UeColors.accent,
      surface: UeColors.white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: UeColors.white,
      foregroundColor: UeColors.textMain,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: UeColors.textMain,
        fontSize: 16,
        fontWeight: FontWeight.w800,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: UeColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: UeColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: UeColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: UeColors.primary, width: 1.5),
      ),
      hintStyle: const TextStyle(color: UeColors.textMuted, fontSize: 13),
    ),
  );
}
