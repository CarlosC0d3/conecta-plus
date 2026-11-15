import 'package:flutter/material.dart';

abstract final class MobileColors {
  static const teal = Color(0xFF08766D);
  static const deepTeal = Color(0xFF064E49);
  static const orange = Color(0xFFF16C32);
  static const paper = Color(0xFFFAF8F4);
  static const mint = Color(0xFFE8F2EE);
  static const ink = Color(0xFF1C3433);
  static const muted = Color(0xFF657572);
  static const line = Color(0xFFD9E1DD);
  static const danger = Color(0xFF9E352C);
  static const success = Color(0xFF2E7D32);

  // Modo Alto Contraste
  static const contrastBg = Color(0xFF0A0F0D);
  static const contrastSurface = Color(0xFF18221F);
  static const contrastText = Color(0xFFFFFFFF);
  static const contrastYellow = Color(0xFFFFD600);
  static const contrastBorder = Color(0xFFFFFFFF);
}

class MobileTheme {
  static ThemeData lightTheme() {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: MobileColors.teal,
        primary: MobileColors.teal,
        secondary: MobileColors.orange,
        surface: MobileColors.paper,
      ),
      scaffoldBackgroundColor: MobileColors.paper,
      useMaterial3: true,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      textTheme: ThemeData.light().textTheme.apply(
            bodyColor: MobileColors.ink,
            displayColor: MobileColors.ink,
          ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: MobileColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: MobileColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: MobileColors.teal, width: 2.0),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: MobileColors.orange,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  static ThemeData highContrastTheme() {
    return ThemeData.dark().copyWith(
      colorScheme: const ColorScheme.dark(
        primary: MobileColors.contrastYellow,
        secondary: MobileColors.contrastYellow,
        surface: MobileColors.contrastSurface,
      ),
      scaffoldBackgroundColor: MobileColors.contrastBg,
      textTheme: ThemeData.dark().textTheme.apply(
            bodyColor: MobileColors.contrastText,
            displayColor: MobileColors.contrastText,
          ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: MobileColors.contrastSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: MobileColors.contrastBorder, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: MobileColors.contrastBorder, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: MobileColors.contrastYellow, width: 2.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: MobileColors.contrastYellow,
          foregroundColor: Colors.black,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Colors.white, width: 2),
          ),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
        ),
      ),
    );
  }
}
