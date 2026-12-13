import 'package:flutter_test/flutter_test.dart';

import 'package:habit_tracker/core/icons/habit_icons.dart';

void main() {
  group('HabitIcons', () {
    test('exposes full Material icon catalog (>2000 icons)', () {
      expect(HabitIcons.count, greaterThan(2000));
      expect(HabitIcons.contains(HabitIcons.defaultName), isTrue);
    });

    test('resolve returns fallback icon for unknown names', () {
      final fallback = HabitIcons.resolve(HabitIcons.defaultName);
      expect(HabitIcons.resolve('non_existent_icon_xyz'), equals(fallback));
    });

    test('empty search surfaces suggested icons first then full catalog', () {
      final results = HabitIcons.search('');
      expect(results.length, equals(HabitIcons.count));
      expect(
        results.take(HabitIcons.suggested.length),
        equals(HabitIcons.suggested),
      );
    });

    test('search normalizes spaces and ranks exact matches first', () {
      final results = HabitIcons.search('Water Drop');
      expect(results, isNotEmpty);
      expect(results.first, equals('water_drop'));
    });

    test('label formats snake_case names for display', () {
      expect(HabitIcons.label('fitness_center'), equals('fitness center'));
    });
  });
}
