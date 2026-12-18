import 'package:flutter/material.dart';

/// Accent colors a user can assign to a habit.
///
/// Values are stored in the database as ARGB integers, so existing entries
/// must never be removed or changed — only appended or re-keyed for defaults.
abstract final class HabitPalette {
  static const int defaultColor = 0xFF7C3AED;

  static const List<int> colors = [
    defaultColor, // Royal Violet
    0xFF4F46E5, // Electric Indigo
    0xFF2563EB, // Cobalt Blue
    0xFF0284C7, // Sky Blue
    0xFF0891B2, // Cyan
    0xFF0E8A7E, // Teal
    0xFF1B7A4E, // Emerald
    0xFF15803D, // Forest
    0xFF65A30D, // Lime
    0xFFD97706, // Amber
    0xFFEA580C, // Tangerine
    0xFFE85D4C, // Sunset Coral
    0xFFDC2626, // Crimson
    0xFFE11D48, // Rose
    0xFFC2408F, // Magenta
    0xFF9333EA, // Orchid
    0xFF7A5C45, // Cocoa
    0xFF475569, // Slate
  ];

  static const Map<int, String> _colorNames = {
    defaultColor: 'Royal Violet',
    0xFF4F46E5: 'Electric Indigo',
    0xFF2563EB: 'Cobalt Blue',
    0xFF0284C7: 'Sky Blue',
    0xFF0891B2: 'Cyan',
    0xFF0E8A7E: 'Teal',
    0xFF1B7A4E: 'Emerald',
    0xFF15803D: 'Forest',
    0xFF65A30D: 'Lime',
    0xFFD97706: 'Amber',
    0xFFEA580C: 'Tangerine',
    0xFFE85D4C: 'Sunset Coral',
    0xFFDC2626: 'Crimson',
    0xFFE11D48: 'Rose',
    0xFFC2408F: 'Magenta',
    0xFF9333EA: 'Orchid',
    0xFF7A5C45: 'Cocoa',
    0xFF475569: 'Slate',
    // Legacy entries preserved for previously saved habits and backups.
    0xFF2F6FDE: 'Blue',
    0xFF5B5BD6: 'Indigo',
    0xFF8E4EC6: 'Violet',
    0xFFE07B1F: 'Orange',
    0xFFD4920A: 'Amber',
    0xFF6B8E23: 'Olive',
    0xFF4A5B66: 'Slate',
  };

  /// Accessible display name for [argb] (e.g. `'Royal Violet'`).
  static String nameOf(int argb) => _colorNames[argb] ?? 'Custom color';

  /// Converts a stored ARGB value to a [Color].
  static Color toColor(int argb) => Color(argb);

  /// Soft background tint for icon containers drawn in [argb].
  static Color tint(int argb) => Color(argb).withValues(alpha: 0.14);
}
