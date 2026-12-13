import 'package:flutter/widgets.dart';

import 'material_icon_catalog.dart';

/// Resolves and searches the Material icons a habit can use.
///
/// Habits store their icon as a stable string name (for example
/// `'water_drop'`) rather than a font code point, so stored data survives
/// icon font updates. Names that no longer exist fall back to [defaultName].
abstract final class HabitIcons {
  /// Icon assigned to new habits and used as a fallback for unknown names.
  static const String defaultName = 'check_circle';

  /// Icons surfaced first when the search query is empty — common habit
  /// themes such as health, fitness, learning, and mindfulness.
  static const List<String> suggested = [
    'check_circle',
    'water_drop',
    'fitness_center',
    'directions_run',
    'directions_walk',
    'self_improvement',
    'spa',
    'bedtime',
    'menu_book',
    'school',
    'edit_note',
    'code',
    'restaurant',
    'local_drink',
    'no_food',
    'smoke_free',
    'medication',
    'favorite',
    'savings',
    'cleaning_services',
    'music_note',
    'brush',
    'language',
    'phone_android',
  ];

  /// Total number of icons available for selection.
  static int get count => materialIconCatalog.length;

  /// Returns the icon for [name], or the [defaultName] icon when unknown.
  static IconData resolve(String name) =>
      materialIconCatalog[name] ?? materialIconCatalog[defaultName]!;

  /// Whether [name] refers to an icon in the catalog.
  static bool contains(String name) => materialIconCatalog.containsKey(name);

  /// Human-readable label for an icon name (`'water_drop'` → `'water drop'`).
  static String label(String name) =>
      name.replaceAll('_', ' ').trim();

  /// Searches all icon names for [query].
  ///
  /// Matching is case-insensitive and treats spaces and underscores alike.
  /// Results are ranked: exact match, then prefix matches, then names
  /// containing the query. An empty query returns [suggested] icons followed
  /// by every other icon alphabetically.
  static List<String> search(String query) {
    final normalized = query.trim().toLowerCase().replaceAll(
          RegExp(r'[\s-]+'),
          '_',
        );

    if (normalized.isEmpty) {
      final available = suggested.where(contains).toList();
      final rest = materialIconCatalog.keys.where(
        (name) => !available.contains(name),
      );
      return [...available, ...rest];
    }

    final exact = <String>[];
    final prefix = <String>[];
    final partial = <String>[];

    for (final name in materialIconCatalog.keys) {
      if (name == normalized) {
        exact.add(name);
      } else if (name.startsWith(normalized)) {
        prefix.add(name);
      } else if (name.contains(normalized)) {
        partial.add(name);
      }
    }

    return [...exact, ...prefix, ...partial];
  }
}
