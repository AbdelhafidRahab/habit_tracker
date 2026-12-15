import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/global_fuctionality/data/models/app_preferences.dart';
import 'package:habit_tracker/core/global_fuctionality/data/repos/settings_repository.dart';
import 'package:habit_tracker/core/global_fuctionality/logic/app_preferences_cubit.dart';
import 'package:habit_tracker/core/reminders/reminder_scheduler.dart';
import 'package:habit_tracker/features/habits/data/models/habit_stats.dart';
import 'package:habit_tracker/features/habits/data/models/schedule.dart';
import 'package:habit_tracker/features/habits/data/repos/completion_repository.dart';
import 'package:habit_tracker/features/habits/data/repos/habit_repository.dart';
import 'package:habit_tracker/features/settings/data/backup_service.dart';

class _RecordingReminderScheduler implements ReminderScheduler {
  bool grantPermission = true;
  int? dailyScheduledMinutes;
  int dailyCancelCount = 0;
  final List<int> syncedHabitIds = [];
  final List<int> cancelledHabitIds = [];
  int syncAllCount = 0;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermission() async => grantPermission;

  @override
  Future<void> scheduleDailyOverview({required int minutes}) async {
    dailyScheduledMinutes = minutes;
  }

  @override
  Future<void> cancelDailyOverview() async {
    dailyScheduledMinutes = null;
    dailyCancelCount += 1;
  }

  @override
  Future<void> syncHabitReminder(Habit habit) async {
    syncedHabitIds.add(habit.id);
  }

  @override
  Future<void> cancelHabitReminder(int habitId) async {
    cancelledHabitIds.add(habitId);
  }

  @override
  Future<void> syncAll({
    required AppPreferences preferences,
    required List<Habit> habits,
  }) async {
    syncAllCount += 1;
  }
}

void main() {
  group('AppPreferences, ReminderTime & WeekdayOrder', () {
    test('formats reminder minutes and parses preferences with safe defaults',
        () {
      expect(ReminderTime.format(0), '12:00 AM');
      expect(ReminderTime.format(9 * 60 + 5), '9:05 AM');
      expect(ReminderTime.format(12 * 60), '12:00 PM');
      expect(ReminderTime.format(20 * 60 + 30), '8:30 PM');

      final fallback = AppPreferences.fromMap(const {
        SettingKeys.themeMode: 'invalid',
        SettingKeys.accentColor: '999',
        SettingKeys.firstDayOfWeek: '3',
        SettingKeys.dailyReminderMinutes: '9999',
      });
      expect(fallback.themeMode, ThemeMode.system);
      expect(fallback.firstDayOfWeek, DateTime.monday);
      expect(fallback.dailyReminderMinutes, ReminderTime.defaultMinutes);
    });

    test('orders weekdays and heatmap rows from Sunday or Saturday', () {
      expect(
        WeekdayOrder.ordered(DateTime.sunday),
        [7, 1, 2, 3, 4, 5, 6],
      );
      expect(
        WeekdayOrder.ordered(DateTime.saturday),
        [6, 7, 1, 2, 3, 4, 5],
      );

      final weeks = StreakCalculator.buildHabitHeatmap(
        scheduleMask: Schedule.everyDay,
        completedDays: const {},
        createdAt: DateTime(2026, 12, 1),
        today: DateTime(2026, 12, 14),
        firstDayOfWeek: DateTime.sunday,
      );
      expect(weeks.first.first.date.weekday, DateTime.sunday);
      expect(weeks.first.last.date.weekday, DateTime.saturday);
    });

    test('computes next future daily and weekly reminder occurrences', () {
      // Monday 2026-12-14 at 10:00
      final now = DateTime(2026, 12, 14, 10, 0);

      // 09:00 already passed today -> tomorrow 09:00
      expect(
        ReminderIds.nextDailyOccurrence(now: now, hour: 9, minute: 0),
        DateTime(2026, 12, 15, 9, 0),
      );

      // Monday 09:00 already passed -> next Monday (Dec 21) at 09:00
      expect(
        ReminderIds.nextWeeklyOccurrence(
          now: now,
          weekday: DateTime.monday,
          hour: 9,
          minute: 0,
        ),
        DateTime(2026, 12, 21, 9, 0),
      );

      // Wednesday 09:00 is 2 days ahead -> Dec 16 at 09:00
      expect(
        ReminderIds.nextWeeklyOccurrence(
          now: now,
          weekday: DateTime.wednesday,
          hour: 9,
          minute: 0,
        ),
        DateTime(2026, 12, 16, 9, 0),
      );
    });
  });

  group('Reminder scheduling & BackupService', () {
    late AppDatabase db;
    late SettingsRepository settingsRepo;
    late HabitRepository habitRepo;
    late CompletionRepository completionRepo;
    late _RecordingReminderScheduler scheduler;
    late BackupService backupService;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      scheduler = _RecordingReminderScheduler();
      settingsRepo = SettingsRepository(db);
      habitRepo = HabitRepository(db, reminderScheduler: scheduler);
      completionRepo = CompletionRepository(db);
      backupService = BackupService(db, reminderScheduler: scheduler);
    });

    tearDown(() async {
      await db.close();
    });

    test('AppPreferencesCubit respects permission grant/denial and syncs habit '
        'reminders on lifecycle changes', () async {
      final cubit = AppPreferencesCubit(
        settingsRepo,
        reminderScheduler: scheduler,
      )..watchPreferences();
      addTearDown(cubit.close);

      scheduler.grantPermission = false;
      expect(await cubit.setDailyReminderEnabled(true), isFalse);
      expect(scheduler.dailyScheduledMinutes, isNull);

      scheduler.grantPermission = true;
      expect(await cubit.setDailyReminderEnabled(true), isTrue);
      expect(scheduler.dailyScheduledMinutes, ReminderTime.defaultMinutes);

      await cubit.setDailyReminderMinutes(7 * 60 + 45);
      expect(scheduler.dailyScheduledMinutes, 465);

      final id = await habitRepo.createHabit(
        name: 'Stretch',
        reminderMinutes: 8 * 60,
      );
      expect(scheduler.syncedHabitIds, contains(id));

      await habitRepo.archiveHabit(id);
      expect(scheduler.cancelledHabitIds, contains(id));

      await habitRepo.deleteHabit(id);
      expect(scheduler.cancelledHabitIds.where((x) => x == id).length, 2);
    });

    test('exports JSON backup and restores via replace and idempotent merge',
        () async {
      await settingsRepo.set(SettingKeys.themeMode, 'dark');
      await settingsRepo.set(SettingKeys.firstDayOfWeek, '7');

      final id = await habitRepo.createHabit(
        name: 'Meditate',
        icon: 'self_improvement',
        scheduleMask: Schedule.weekdays,
        reminderMinutes: 6 * 60 + 30,
      );
      await completionRepo.toggleCompletion(id, DateTime(2026, 12, 11));
      await completionRepo.toggleCompletion(id, DateTime(2026, 12, 14));

      final json = await backupService.createBackupJson(
        now: DateTime(2026, 12, 14, 22, 0),
      );
      final bundle = backupService.parseAndValidate(json);
      expect(bundle.habits, hasLength(1));
      expect(bundle.habits.single.reminderMinutes, 390);
      expect(bundle.completions, hasLength(2));

      // Add another local habit, then test idempotent Merge.
      final localOnlyId = await habitRepo.createHabit(name: 'Drink water');
      await completionRepo.toggleCompletion(
        localOnlyId,
        DateTime(2026, 12, 14),
      );

      final mergeReport = await backupService.applyBackup(
        bundle,
        mode: BackupImportMode.merge,
      );
      // Meditate already exists with both completions -> 0 duplicates added.
      expect(mergeReport.habitsImported, 0);
      expect(mergeReport.completionsImported, 0);
      expect(await habitRepo.getAllHabits(), hasLength(2));

      // Replace wipes local-only data and restores exact backup contents.
      final replaceReport = await backupService.applyBackup(
        bundle,
        mode: BackupImportMode.replace,
      );
      expect(replaceReport.habitsImported, 1);
      expect(replaceReport.completionsImported, 2);

      final restoredHabits = await habitRepo.getAllHabits();
      expect(restoredHabits, hasLength(1));
      expect(restoredHabits.single.name, 'Meditate');
      expect(restoredHabits.single.reminderMinutes, 390);
      expect(await settingsRepo.get(SettingKeys.themeMode), 'dark');
      expect(scheduler.syncAllCount, greaterThanOrEqualTo(2));
    });

    test('rejects invalid backup JSON before touching the database', () {
      expect(
        () => backupService.parseAndValidate('not json'),
        throwsA(isA<BackupFormatException>()),
      );
      expect(
        () => backupService.parseAndValidate('{"app": "other_app"}'),
        throwsA(isA<BackupFormatException>()),
      );
    });
  });
}
