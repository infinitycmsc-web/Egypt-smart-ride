import 'package:flutter/material.dart';

const brandNavy = Color(0xFF102B62);
const brandBlue = Color(0xFF155EEF);
const brandYellow = Color(0xFFFFC928);
const pageBg = Color(0xFFF4F6FA);

ThemeData buildAppTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: brandNavy,
    onPrimary: Colors.white,
    secondary: brandYellow,
    onSecondary: brandNavy,
    error: Color(0xFFBA1A1A),
    onError: Colors.white,
    surface: Colors.white,
    onSurface: Color(0xFF182230),
    outline: Color(0xFFD9E0EA),
    outlineVariant: Color(0xFFE8EDF4),
    shadow: Color(0x1A102B62),
    scrim: Colors.black54,
    inverseSurface: Color(0xFF263449),
    onInverseSurface: Colors.white,
    inversePrimary: Color(0xFFB9C9FF),
    surfaceTint: brandBlue,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: pageBg,
    appBarTheme: const AppBarTheme(
      backgroundColor: pageBg,
      foregroundColor: brandNavy,
      centerTitle: false,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: Color(0xFFE8EDF4)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFF7F8FB),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: brandYellow,
        foregroundColor: brandNavy,
        minimumSize: const Size.fromHeight(54),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: const Color(0xFFFFF2C5),
      elevation: 8,
      labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
        fontSize: 11,
        fontWeight: states.contains(WidgetState.selected) ? FontWeight.w800 : FontWeight.w500,
        color: brandNavy,
      )),
    ),
  );
}
