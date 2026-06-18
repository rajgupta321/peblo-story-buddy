import 'package:flutter/material.dart';

class PebloTokens {
  PebloTokens._();

  // Palette — named, not just hex dumps, so usage intent stays legible
  // at call sites.
  static const Color duskForestDeep = Color(0xFF1F2A44); // background base
  static const Color duskForestMid =
      Color(0xFF2E3D63); // background gradient end
  static const Color moonGlow = Color(0xFFF4E9D8); // primary text on dark
  static const Color pipGearBlue =
      Color(0xFF4FC3E8); // brand/accent — Pip's gear
  static const Color leafGreen = Color(0xFF6FCF97); // success
  static const Color emberCoral = Color(0xFFFF7A6B); // error / warm warning
  static const Color cardCream = Color(0xFFFFF8EE); // story/quiz card surface

  static const double radiusCard = 28.0;
  static const double radiusButton = 24.0;
  static const double radiusOption = 18.0;

  static const Duration motionQuick = Duration(milliseconds: 220);
  static const Duration motionMedium = Duration(milliseconds: 420);

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [duskForestDeep, duskForestMid],
  );

  static TextTheme textTheme(TextTheme base) {
    return base.copyWith(
      headlineMedium: base.headlineMedium?.copyWith(
        color: moonGlow,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.2,
      ),
      titleLarge: base.titleLarge?.copyWith(
        color: duskForestDeep,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: base.bodyLarge?.copyWith(
        color: duskForestDeep,
        fontWeight: FontWeight.w500,
        height: 1.4,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        color: moonGlow,
        height: 1.35,
      ),
    );
  }
}
