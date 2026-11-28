import 'package:flutter/material.dart';

abstract final class AppColors {
  static const green = Color(0xFF28643C);
  static const darkGreen = Color(0xFF17482B);
  static const freshGreen = Color(0xFF65A64E);
  static const softGreen = Color(0xFFE8F3E4);
  static const gold = Color(0xFFE5B84B);
  static const darkGold = Color(0xFF9C6B18);
  static const lightGold = Color(0xFFFFF3D2);
  static const background = Color(0xFFFAFAF1);
  static const text = Color(0xFF202A20);
  static const muted = Color(0xFF687568);
  static const border = Color(0xFFE2E9DD);
  static const positive = Color(0xFF16803D);
  static const negative = Color(0xFFDC2626);
}

ThemeData buildAppTheme({required Brightness brightness}) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.green,
    brightness: brightness,
    primary: AppColors.green,
    secondary: AppColors.gold,
    surface: dark ? const Color(0xFF17221A) : Colors.white,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark
        ? const Color(0xFF111A14)
        : AppColors.background,
    fontFamily: 'Roboto',
    appBarTheme: AppBarTheme(
      backgroundColor: dark ? const Color(0xFF111A14) : AppColors.background,
      foregroundColor: dark ? Colors.white : AppColors.text,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: dark ? Colors.white : AppColors.text,
        fontSize: 22,
        fontWeight: FontWeight.w800,
      ),
    ),
    cardTheme: CardThemeData(
      color: scheme.surface,
      elevation: dark ? 0 : 1.5,
      shadowColor: const Color(0x14283C24),
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: dark ? const Color(0xFF29382C) : AppColors.border,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? const Color(0xFF202D23) : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.green, width: 1.5),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 72,
      backgroundColor: scheme.surface,
      indicatorColor: AppColors.softGreen,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 11,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      side: const BorderSide(color: AppColors.border),
    ),
  );
}
