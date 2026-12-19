import 'package:flutter/material.dart';

/// Habit Tracker design tokens — Royal Violet brand on crisp obsidian dark and
/// cool white light surfaces.
abstract final class AppColors {
  // Brand (Royal Violet)
  static const Color primary = Color(0xFF7C3AED);
  static const Color primaryDark = Color(0xFF5B21B6);
  static const Color primaryTint = Color(0xFFEDE9FE);
  static const Color primaryOnDark = Color(0xFF8B5CF6);
  static const Color primaryContainerDark = Color(0xFF2E1F5E);
  static const Color ink = Color(0xFF141320);

  // Status / accents
  static const Color coral = Color(0xFFE85D4C);
  static const Color coralTint = Color(0xFFFDECEA);
  static const Color amber = Color(0xFFF59E0B);
  static const Color amberTint = Color(0xFFFEF3C7);
  static const Color success = Color(0xFF10B981);
  static const Color successTint = Color(0xFFD1FAE5);
  static const Color error = Color(0xFFDC2626);
  static const Color errorDark = Color(0xFFF87171);

  // Light surfaces
  static const Color background = Color(0xFFF6F6FA);
  static const Color surface = Color(0xFFFFFFFF);

  // Light text
  static const Color textPrimary = Color(0xFF141320);
  static const Color textSecondary = Color(0xFF5C5A70);
  static const Color textMuted = Color(0xFF8E8CA3);

  // Light borders
  static const Color border = Color(0xFFE6E5F0);
  static const Color borderStrong = Color(0xFFCFCDE0);

  // Dark surfaces (deep obsidian + crisp elevated charcoal)
  static const Color darkBackground = Color(0xFF0B0B10);
  static const Color darkNavBar = Color(0xFF0F0F17);
  static const Color darkSurface = Color(0xFF14141D);
  static const Color darkSurfaceElevated = Color(0xFF1C1C28);

  // Dark text
  static const Color darkTextPrimary = Color(0xFFF5F5F8);
  static const Color darkTextSecondary = Color(0xFFA0A0B5);
  static const Color darkTextMuted = Color(0xFF6A6A82);

  // Dark borders
  static const Color darkBorder = Color(0xFF242433);
  static const Color darkBorderStrong = Color(0xFF36364A);
}
