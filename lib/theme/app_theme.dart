import 'package:flutter/material.dart';

class AppTheme {
  // Назви залишені старі, щоб не чіпати інші файли.
  // green = основний акцент, lightGreen = світлий фон елементів.
  static const green = Color(0xFF7B61D6);
  static const lightGreen = Color(0xFFE6DEFA);
  static const ink = Color(0xFF2F2A4D);
  static const cream = Color(0xFFF8F4FF);
  static const peach = Color(0xFFEFE8FF);
  static const danger = Color(0xFFD9534F);

  static const bgGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [cream, peach],
  );

  static BoxDecoration cardDecoration([double radius = 24]) => BoxDecoration(
    color: Colors.white.withValues(alpha: 0.78),
    borderRadius: BorderRadius.circular(radius),
    boxShadow: [
      BoxShadow(
        color: green.withValues(alpha: 0.10),
        blurRadius: 18,
        offset: const Offset(0, 8),
      ),
    ],
  );

  static OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: color, width: width),
      );

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: green,
        brightness: Brightness.light,
      ).copyWith(primary: green, onSurface: ink),
      scaffoldBackgroundColor: Colors.transparent,
      textTheme: ThemeData.light().textTheme.apply(
        bodyColor: ink,
        displayColor: ink,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.9),
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: _border(lightGreen),
        enabledBorder: _border(lightGreen),
        focusedBorder: _border(green, 1.8),
        errorBorder: _border(danger),
        focusedErrorBorder: _border(danger, 1.8),
        prefixIconColor: green,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: green,
          foregroundColor: Colors.white,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: green,
          side: const BorderSide(color: green),
          shape: const StadiumBorder(),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: green,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}