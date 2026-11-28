import 'package:flutter/material.dart';

/// Habit Tracker design tokens — Emerald & Ink (growth, calm, focus).
abstract final class AppColors {
  // Brand
  static const Color emerald = Color(0xFF1B7A4E);
  static const Color emeraldDark = Color(0xFF125C3A);
  static const Color emeraldTint = Color(0xFFE6F5EE);
  static const Color ink = Color(0xFF14241C);

  // Status / accents
  static const Color coral = Color(0xFFE85D4C);
  static const Color coralTint = Color(0xFFFDECEA);
  static const Color amber = Color(0xFFD4920A);
  static const Color amberTint = Color(0xFFFDF4DC);
  static const Color success = Color(0xFF1A8050);
  static const Color successTint = Color(0xFFE5F5ED);
  static const Color error = Color(0xFFC0392B);

  // Surfaces
  static const Color background = Color(0xFFF0F5F2);
  static const Color surface = Color(0xFFFFFFFF);

  // Text
  static const Color textPrimary = Color(0xFF14241C);
  static const Color textSecondary = Color(0xFF4A6356);
  static const Color textMuted = Color(0xFF8AA396);

  // Borders
  static const Color border = Color(0xFFD5E5DC);
  static const Color borderStrong = Color(0xFFB0C9BA);
}
