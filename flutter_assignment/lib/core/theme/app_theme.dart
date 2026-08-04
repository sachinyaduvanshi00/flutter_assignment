import 'package:flutter/material.dart';

abstract final class AppTheme {
  static ThemeData get lightTheme {
    const Color seedColor = Colors.indigo;

    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: seedColor,
      ),
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF7F7FA),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
      ),
      cardTheme: const CardThemeData(
        elevation: 1,
        margin: EdgeInsets.zero,
      ),
    );
  }
}