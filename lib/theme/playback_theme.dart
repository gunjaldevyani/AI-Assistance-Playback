import 'package:flutter/material.dart';

class PlaybackTheme {
  static const Color bgTop = Color(0xFFF6FFE9);
  static const Color bgMid = Color(0xFFE7FFC8);
  static const Color bgBottom = Color(0xFFD7F76B);

  static const Color primary = Color(0xFF4565F2);
  static const Color secondary = Color(0xFF5C53CF);
  static const Color accent = Color(0xFF89E050);

  static const Color ink = Color(0xFF1D276E);
  static const Color muted = Color(0xFF60709A);

  static LinearGradient backgroundGradient = const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [bgTop, bgMid, bgBottom],
  );

  static ThemeData theme() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: primary),
      scaffoldBackgroundColor: const Color(0xFFF4FFE8),
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: ink,
      ),
      sliderTheme: base.sliderTheme.copyWith(
        activeTrackColor: primary,
        inactiveTrackColor: Colors.white,
        thumbColor: accent,
        overlayColor: const Color(0x334565F2),
        trackHeight: 6,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        selectedItemColor: primary,
        unselectedItemColor: Color(0xFF6B7899),
        backgroundColor: Color(0xFFF6FFE8),
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}

