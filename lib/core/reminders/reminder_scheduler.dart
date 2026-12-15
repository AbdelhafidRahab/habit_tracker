import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/global_fuctionality/data/models/app_preferences.dart';
import 'package:habit_tracker/features/habits/data/models/schedule.dart';

/// Schedules and cancels on-device reminder notifications.
abstract interface class ReminderScheduler {
  /// Initializes notification channels and timezone data.
  Future<void> initialize();

  /// Requests runtime notification permission where required by the OS.
  ///
  /// Returns `true` when notifications are permitted (or no prompt is needed).
  Future<bool> requestPermission();

  /// Schedules a recurring daily check-in reminder at [minutes] past midnight.
  Future<void> scheduleDailyOverview({required int minutes});

  /// Cancels the recurring daily check-in reminder.
  Future<void> cancelDailyOverview();

  /// Reconciles weekly notifications for [habit] according to its schedule,
  /// archive state, and `reminderMinutes`.
  Future<void> syncHabitReminder(Habit habit);

  /// Cancels all scheduled weekday notifications for [habitId].
  Future<void> cancelHabitReminder(int habitId);

  /// Reconciles the global daily reminder and all [habits] reminders.
  Future<void> syncAll({
    required AppPreferences preferences,
    required List<Habit> habits,
  });
}

/// No-op scheduler used in unit and widget tests or unsupported platforms.
final class NoopReminderScheduler implements ReminderScheduler {
  const NoopReminderScheduler();

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> scheduleDailyOverview({required int minutes}) async {}

  @override
  Future<void> cancelDailyOverview() async {}

  @override
  Future<void> syncHabitReminder(Habit habit) async {}

  @override
  Future<void> cancelHabitReminder(int habitId) async {}

  @override
  Future<void> syncAll({
    required AppPreferences preferences,
    required List<Habit> habits,
  }) async {}
}

/// Deterministic notification ID helpers exposed for unit testing.
abstract final class ReminderIds {
  static const int dailyOverviewId = 1;

  /// Unique notification ID for [habitId] on [weekday] (`1` = Mon … `7` = Sun).
  static int forHabitWeekday(int habitId, int weekday) =>
      1000 + habitId * 10 + weekday;

  /// Computes the next future local occurrence of [hour]:[minute].
  static DateTime nextDailyOccurrence({
    required DateTime now,
    required int hour,
    required int minute,
  }) {
    var candidate = DateTime(now.year, now.month, now.day, hour, minute);
    if (!candidate.isAfter(now)) {
      candidate = DateTime(now.year, now.month, now.day + 1, hour, minute);
    }
    return candidate;
  }

  /// Computes the next future local occurrence of [weekday] (`1..7`) at
  /// [hour]:[minute].
  static DateTime nextWeeklyOccurrence({
    required DateTime now,
    required int weekday,
    required int hour,
    required int minute,
  }) {
    final daysAhead = (weekday - now.weekday + 7) % 7;
    var candidate = DateTime(
      now.year,
      now.month,
      now.day + daysAhead,
      hour,
      minute,
    );
    if (!candidate.isAfter(now)) {
      candidate = DateTime(
        candidate.year,
        candidate.month,
        candidate.day + 7,
        hour,
        minute,
      );
    }
    return candidate;
  }
}

/// Production [ReminderScheduler] backed by `flutter_local_notifications`.
final class FlutterLocalNotificationsScheduler implements ReminderScheduler {
  FlutterLocalNotificationsScheduler({
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const String _dailyChannelId = 'habit_tracker_daily';
  static const String _habitChannelId = 'habit_tracker_habits';

  bool get _supportsPluginInit =>
      Platform.isAndroid ||
      Platform.isIOS ||
      Platform.isMacOS ||
      Platform.isLinux;

  /// Linux's freedesktop notification specification supports immediate display
  /// only, whereas Android, iOS, and macOS support OS-scheduled alarms.
  bool get _supportsZonedScheduling =>
      Platform.isAndroid || Platform.isIOS || Platform.isMacOS;

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    _configureLocalTimeZone();

    if (!_supportsPluginInit) {
      _initialized = true;
      return;
    }

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
      macOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
      linux: LinuxInitializationSettings(
        defaultActionName: 'Open Habit Tracker',
      ),
    );

    await _plugin.initialize(settings);
    _initialized = true;
  }

  @override
  Future<bool> requestPermission() async {
    await initialize();
    if (Platform.isAndroid) {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await android?.requestNotificationsPermission();
      return granted ?? true;
    }
    if (Platform.isIOS) {
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      final granted = await ios?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? true;
    }
    if (Platform.isMacOS) {
      final macos = _plugin.resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin>();
      final granted = await macos?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? true;
    }
    return true;
  }

  @override
  Future<void> scheduleDailyOverview({required int minutes}) async {
    await initialize();
    if (!_supportsZonedScheduling) return;

    final hour = (minutes ~/ 60).clamp(0, 23);
    final minute = (minutes % 60).clamp(0, 59);
    final next = ReminderIds.nextDailyOccurrence(
      now: DateTime.now(),
      hour: hour,
      minute: minute,
    );

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _dailyChannelId,
        'Daily Reminders',
        channelDescription: 'Daily reminder to review and check off habits.',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: DarwinNotificationDetails(),
      macOS: DarwinNotificationDetails(),
    );

    await _plugin.zonedSchedule(
      ReminderIds.dailyOverviewId,
      'Habit Tracker',
      'Take a moment to check off your habits for today.',
      _toTzDateTime(next),
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  @override
  Future<void> cancelDailyOverview() async {
    await initialize();
    if (!_supportsPluginInit) return;
    await _plugin.cancel(ReminderIds.dailyOverviewId);
  }

  @override
  Future<void> syncHabitReminder(Habit habit) async {
    await initialize();
    await cancelHabitReminder(habit.id);
    if (!_supportsZonedScheduling) return;

    final minutes = habit.reminderMinutes;
    if (habit.archivedAt != null || minutes == null || habit.scheduleMask == 0) {
      return;
    }

    final hour = (minutes ~/ 60).clamp(0, 23);
    final minute = (minutes % 60).clamp(0, 59);
    final now = DateTime.now();

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _habitChannelId,
        'Habit Reminders',
        channelDescription: 'Scheduled reminders for individual habits.',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
      macOS: DarwinNotificationDetails(),
    );

    for (final weekday in Schedule.activeDays(habit.scheduleMask)) {
      final next = ReminderIds.nextWeeklyOccurrence(
        now: now,
        weekday: weekday,
        hour: hour,
        minute: minute,
      );
      await _plugin.zonedSchedule(
        ReminderIds.forHabitWeekday(habit.id, weekday),
        habit.name,
        'Time for your scheduled habit.',
        _toTzDateTime(next),
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }

  @override
  Future<void> cancelHabitReminder(int habitId) async {
    await initialize();
    if (!_supportsPluginInit) return;
    for (var weekday = DateTime.monday;
        weekday <= DateTime.sunday;
        weekday++) {
      await _plugin.cancel(ReminderIds.forHabitWeekday(habitId, weekday));
    }
  }

  @override
  Future<void> syncAll({
    required AppPreferences preferences,
    required List<Habit> habits,
  }) async {
    await initialize();
    if (preferences.dailyReminderEnabled) {
      await scheduleDailyOverview(minutes: preferences.dailyReminderMinutes);
    } else {
      await cancelDailyOverview();
    }
    for (final habit in habits) {
      await syncHabitReminder(habit);
    }
  }

  static tz.TZDateTime _toTzDateTime(DateTime localWallTime) {
    return tz.TZDateTime(
      tz.local,
      localWallTime.year,
      localWallTime.month,
      localWallTime.day,
      localWallTime.hour,
      localWallTime.minute,
    );
  }

  static void _configureLocalTimeZone() {
    tz_data.initializeTimeZones();
    final locations = tz.timeZoneDatabase.locations;

    // 1. Try OS timezone files on Unix-like systems (/etc/timezone or symlink).
    try {
      final etcTz = File('/etc/timezone');
      if (etcTz.existsSync()) {
        final candidate = etcTz.readAsStringSync().trim();
        if (locations.containsKey(candidate)) {
          tz.setLocalLocation(locations[candidate]!);
          return;
        }
      }
      final localtime = File('/etc/localtime');
      if (localtime.existsSync()) {
        final resolved = localtime.resolveSymbolicLinksSync();
        const marker = 'zoneinfo/';
        final idx = resolved.indexOf(marker);
        if (idx != -1) {
          final candidate = resolved.substring(idx + marker.length);
          if (locations.containsKey(candidate)) {
            tz.setLocalLocation(locations[candidate]!);
            return;
          }
        }
      }
    } catch (_) {
      // Ignore filesystem restrictions on sandboxed mobile OSes.
    }

    // 2. Try Dart's reported timezone name directly if it is an IANA key.
    final now = DateTime.now();
    if (locations.containsKey(now.timeZoneName)) {
      tz.setLocalLocation(locations[now.timeZoneName]!);
      return;
    }

    // 3. Match an IANA location sharing current, winter, and summer offsets.
    final jan = DateTime(now.year, 1, 1);
    final jul = DateTime(now.year, 7, 1);
    tz.Location? offsetOnlyMatch;

    for (final location in locations.values) {
      final matchesNow =
          tz.TZDateTime.from(now, location).timeZoneOffset == now.timeZoneOffset;
      if (!matchesNow) continue;
      offsetOnlyMatch ??= location;

      final matchesJan =
          tz.TZDateTime.from(jan, location).timeZoneOffset == jan.timeZoneOffset;
      final matchesJul =
          tz.TZDateTime.from(jul, location).timeZoneOffset == jul.timeZoneOffset;
      if (matchesJan && matchesJul) {
        tz.setLocalLocation(location);
        return;
      }
    }

    if (offsetOnlyMatch != null) {
      tz.setLocalLocation(offsetOnlyMatch);
    }
  }
}
