import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const black = Color(0xFF101410);
  static const moss = Color(0xFF354C36);
  static const canvas = Color(0xFFF5F7F4);
  static const border = Color(0xFFDCE3DB);
  static const danger = Color(0xFFB42318);

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        fontFamily: 'Inter',
        scaffoldBackgroundColor: canvas,
        colorScheme: ColorScheme.fromSeed(
          seedColor: moss,
          primary: moss,
          surface: Colors.white,
          error: danger,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: border),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: border),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: canvas,
          foregroundColor: black,
          surfaceTintColor: Colors.transparent,
        ),
        focusColor: moss.withValues(alpha: .18),
      );
}
