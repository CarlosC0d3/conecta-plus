import 'package:flutter/material.dart';

abstract final class MobileColors {
  static const teal = Color(0xFF00564F);
  static const deepTeal = Color(0xFF00564F);
  static const orange = Color(0xFFF47735);
  static const paper = Color(0xFFFAF7F2);
  static const mint = Color(0xFFE8F2EE);
  static const ink = Color(0xFF19332F);
  static const muted = Color(0xFF51645E);
  static const line = Color(0xFFCED8D3);
  static const danger = Color(0xFFB3261E);
  static const success = Color(0xFF28733E);
  static const contrastBg = Color(0xFF101815);
  static const contrastSurface = Color(0xFF18221F);
  static const contrastText = Colors.white;
  static const contrastYellow = Color(0xFFFFDF32);
  static const contrastBorder = Colors.white;
}

class MobileTheme {
  static ThemeData lightTheme() => _theme(false);
  static ThemeData highContrastTheme() => _theme(true);

  static ThemeData _theme(bool high) {
    final scheme = high
        ? const ColorScheme.dark(primary: MobileColors.contrastYellow, onPrimary: Colors.black, secondary: MobileColors.contrastYellow, onSecondary: Colors.black, surface: MobileColors.contrastSurface, onSurface: Colors.white, onSurfaceVariant: Colors.white, outline: Colors.white, surfaceContainerHighest: Color(0xFF26342E), error: Color(0xFFFFB4AB))
        : const ColorScheme.light(primary: MobileColors.teal, onPrimary: Colors.white, secondary: MobileColors.orange, onSecondary: MobileColors.ink, surface: Colors.white, onSurface: MobileColors.ink, onSurfaceVariant: MobileColors.muted, outline: MobileColors.line, surfaceContainerHighest: MobileColors.mint, error: MobileColors.danger);
    final base = ThemeData(useMaterial3: true, colorScheme: scheme, brightness: high ? Brightness.dark : Brightness.light);
    return base.copyWith(
      scaffoldBackgroundColor: high ? MobileColors.contrastBg : MobileColors.paper,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      textTheme: base.textTheme.copyWith(
        bodyLarge: TextStyle(fontSize: 18, height: 1.5, color: scheme.onSurface),
        bodyMedium: TextStyle(fontSize: 16, height: 1.5, color: scheme.onSurface),
        bodySmall: TextStyle(fontSize: 14, height: 1.4, color: scheme.onSurfaceVariant),
        titleLarge: TextStyle(fontSize: 23, height: 1.25, fontWeight: FontWeight.w800, color: scheme.onSurface),
      ),
      appBarTheme: AppBarTheme(backgroundColor: high ? MobileColors.contrastBg : MobileColors.paper, foregroundColor: scheme.onSurface, elevation: 0, scrolledUnderElevation: 0, centerTitle: false, titleTextStyle: TextStyle(fontSize: 21, fontWeight: FontWeight.w700, height: 1.25, color: scheme.onSurface)),
      cardTheme: CardThemeData(color: scheme.surface, surfaceTintColor: Colors.transparent, elevation: 0, margin: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: scheme.outline))),
      dividerTheme: DividerThemeData(color: scheme.outline, space: 24),
      iconTheme: IconThemeData(color: scheme.primary),
      navigationBarTheme: NavigationBarThemeData(backgroundColor: scheme.surface, indicatorColor: scheme.surfaceContainerHighest, labelTextStyle: WidgetStatePropertyAll(TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: scheme.onSurface)), iconTheme: WidgetStatePropertyAll(IconThemeData(color: scheme.primary)), height: 80),
      inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: scheme.surface, labelStyle: TextStyle(color: scheme.onSurfaceVariant), hintStyle: TextStyle(color: scheme.onSurfaceVariant), contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),borderSide: BorderSide(color: scheme.outline)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),borderSide: BorderSide(color: scheme.outline)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),borderSide: BorderSide(color: scheme.primary,width: 2))),
      elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(backgroundColor: high ? scheme.primary : MobileColors.orange, foregroundColor: high ? Colors.black : MobileColors.ink, minimumSize: const Size.fromHeight(54), padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), textStyle: const TextStyle(fontSize: 17,fontWeight: FontWeight.w800))),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(minimumSize: const Size(48,52), padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)))),
      outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(foregroundColor: scheme.primary, minimumSize: const Size(48,52), side: BorderSide(color: scheme.primary), padding: const EdgeInsets.symmetric(horizontal: 16,vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)))),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(minimumSize: const Size(48,48),textStyle: const TextStyle(fontSize: 16,fontWeight: FontWeight.w700))),
      chipTheme: base.chipTheme.copyWith(backgroundColor: scheme.surfaceContainerHighest, labelStyle: TextStyle(color: scheme.onSurface,fontSize: 14),side: BorderSide.none),
    );
  }
}
