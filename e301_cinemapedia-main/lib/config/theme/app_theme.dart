import 'package:flutter/material.dart';

class AppTheme {
  ThemeData getTheme() {
    const background = Color(0xff0c1118);
    final colors = ColorScheme.fromSeed(
      seedColor: const Color(0xff30c982),
      brightness: Brightness.dark,
      surface: const Color(0xff141c25),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
