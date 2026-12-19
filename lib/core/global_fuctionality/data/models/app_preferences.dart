import 'package:flutter/material.dart';

import 'package:habit_tracker/features/habits/data/models/schedule.dart';

/// Canonical keys persisted in the `app_settings` table.
abstract final class SettingKeys {
  static const String themeMode = 'theme_mode';
  static const String firstDayOfWeek = 'first_day_of_week';
  static const String weekendMask = 'weekend_mask';
}

/// Utilities for formatting and converting local reminder times stored as
/// minutes since midnight (`0..1439`).
abstract final class ReminderTime {
  /// Default reminder time when enabling a habit reminder: 09:00.
  static const int defaultMinutes = 9 * 60;

  static bool isValid(int minutes) => minutes >= 0 && minutes < 24 * 60;

  static TimeOfDay toTimeOfDay(int minutes) => TimeOfDay(
        hour: (minutes ~/ 60).clamp(0, 23),
        minute: (minutes % 60).clamp(0, 59),
      );

  static int fromTimeOfDay(TimeOfDay time) => time.hour * 60 + time.minute;

  /// Formats [minutes] as a 24-hour clock string (e.g. `09:05`, `20:00`).
  static String format(int minutes) {
    final hour24 = (minutes ~/ 60).clamp(0, 23);
    final minute = (minutes % 60).clamp(0, 59);
    final paddedHour = hour24.toString().padLeft(2, '0');
    final paddedMinute = minute.toString().padLeft(2, '0');
    return '$paddedHour:$paddedMinute';
  }
}

/// Utilities for ordering weekdays relative to the user's chosen first day of
/// the week (`Saturday`, `Sunday`, or `Monday`).
abstract final class WeekdayOrder {
  static const List<int> supportedFirstDays = [
    DateTime.saturday,
    DateTime.sunday,
    DateTime.monday,
  ];

  static const int defaultFirstDay = DateTime.saturday;

  static const List<String> _initials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const List<String> _shortNames = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  static const List<String> _fullNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  /// Returns the 7 [DateTime] weekday values (`1..7`) starting at
  /// [firstDayOfWeek].
  static List<int> ordered(int firstDayOfWeek) {
    final normalized =
        (firstDayOfWeek >= 1 && firstDayOfWeek <= 7) ? firstDayOfWeek : 1;
    return [
      for (var i = 0; i < 7; i++) ((normalized - 1 + i) % 7) + 1,
    ];
  }

  /// Single-letter weekday initial (`'M'`, `'T'`, …).
  static String initial(int weekday) => _initials[(weekday - 1) % 7];

  /// Three-letter weekday abbreviation (`'Mon'`, `'Tue'`, …).
  static String shortName(int weekday) => _shortNames[(weekday - 1) % 7];

  /// Full English weekday name (`'Monday'`, …).
  static String fullName(int weekday) => _fullNames[(weekday - 1) % 7];

  /// Offset (`0..6`) of [weekday] from [firstDayOfWeek].
  static int offsetFromStart(int weekday, int firstDayOfWeek) =>
      (weekday - firstDayOfWeek + 7) % 7;
}

/// Immutable snapshot of user preferences backed by `app_settings`.
final class AppPreferences {
  const AppPreferences({
    this.themeMode = ThemeMode.system,
    this.firstDayOfWeek = WeekdayOrder.defaultFirstDay,
    this.weekendMask = Schedule.weekends,
  });

  final ThemeMode themeMode;
  final int firstDayOfWeek;

  /// Bitmask of days treated as weekends (e.g. `Sat | Sun` or `Fri | Sat`).
  final int weekendMask;

  /// Complementary bitmask of days treated as weekdays.
  int get weekdaysMask => Schedule.everyDay & ~weekendMask;

  /// Parses preferences from a raw settings map, falling back to safe defaults
  /// for any unset or malformed entry.
  factory AppPreferences.fromMap(Map<String, String> raw) {
    final mode = switch (raw[SettingKeys.themeMode]) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    final parsedFirstDay = int.tryParse(raw[SettingKeys.firstDayOfWeek] ?? '');
    final firstDay = parsedFirstDay != null &&
            WeekdayOrder.supportedFirstDays.contains(parsedFirstDay)
        ? parsedFirstDay
        : WeekdayOrder.defaultFirstDay;

    final parsedWeekend = int.tryParse(raw[SettingKeys.weekendMask] ?? '');
    final weekendMask = parsedWeekend != null &&
            parsedWeekend > 0 &&
            parsedWeekend < Schedule.everyDay
        ? parsedWeekend
        : Schedule.weekends;

    return AppPreferences(
      themeMode: mode,
      firstDayOfWeek: firstDay,
      weekendMask: weekendMask,
    );
  }

  static String encodeThemeMode(ThemeMode mode) => switch (mode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppPreferences &&
          other.themeMode == themeMode &&
          other.firstDayOfWeek == firstDayOfWeek &&
          other.weekendMask == weekendMask;

  @override
  int get hashCode => Object.hash(
        themeMode,
        firstDayOfWeek,
        weekendMask,
      );
}
