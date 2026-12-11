import 'package:flutter/material.dart';

enum Season { spring, summer, autumn, winter }

class SeasonTheme {
  static Season current() {
    final m = DateTime.now().month;
    if (m >= 3 && m <= 5) return Season.spring;
    if (m >= 6 && m <= 8) return Season.summer;
    if (m >= 9 && m <= 11) return Season.autumn;
    return Season.winter;
  }

  static const _seeds = {
    Season.spring: Color(0xFFE86FA5),
    Season.summer: Color(0xFF2BB5A0),
    Season.autumn: Color(0xFFE08A3C),
    Season.winter: Color(0xFF7C5CFF),
  };

  static const _gradients = {
    Season.spring: [Color(0xFF2A1033), Color(0xFF7A2E6E)],
    Season.summer: [Color(0xFF0F2A33), Color(0xFF1F6B66)],
    Season.autumn: [Color(0xFF2B1A10), Color(0xFF8A4520)],
    Season.winter: [Color(0xFF1A1033), Color(0xFF4A35A0)],
  };

  static List<Color> gradient(Season s) => _gradients[s]!;

  static const _backgroundFiles = {
    Season.winter: 'moonlit_books.png',
    // інші сезони додамо, коли будуть картинки
  };

  static String? backgroundImage(Season s) {
    final file = _backgroundFiles[s];
    return file == null ? null : 'assets/bg/$file';
  }

  static ThemeData of(Season s) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _seeds[s]!,
        brightness: Brightness.dark,
      ).copyWith(primary: _seeds[s]!),
      scaffoldBackgroundColor: Colors.transparent,
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
    );
  }
}