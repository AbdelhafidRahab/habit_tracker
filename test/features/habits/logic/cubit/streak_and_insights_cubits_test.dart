import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/features/habits/data/models/schedule.dart';
import 'package:habit_tracker/features/habits/data/repos/completion_repository.dart';
import 'package:habit_tracker/features/habits/data/repos/habit_repository.dart';
import 'package:habit_tracker/features/habits/logic/cubit/habit_detail_cubit.dart';
import 'package:habit_tracker/features/today/logic/cubit/today_cubit.dart';

void main() {
  late AppDatabase db;
  late HabitRepository habitRepo;
  late CompletionRepository completionRepo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    habitRepo = HabitRepository(db);
    completionRepo = CompletionRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('HabitDetailCubit', () {
    test('emits notFound for unknown habit id', () async {
      final cubit = HabitDetailCubit(habitRepo, completionRepo)
        ..watchHabit(404);
      addTearDown(cubit.close);

      final state =
          await cubit.stream.firstWhere((s) => s is! HabitDetailLoading);
      expect(state, isA<HabitDetailNotFound>());
    });

    test('computes streaks reactively and toggles today completion', () async {
      final today = DateTime(2026, 12, 13, 14, 0);
      final id = await habitRepo.createHabit(
        name: 'Journal',
        scheduleMask: Schedule.everyDay,
      );
      await completionRepo.toggleCompletion(id, DateTime(2026, 12, 11));
      await completionRepo.toggleCompletion(id, DateTime(2026, 12, 12));

      final cubit = HabitDetailCubit(
        habitRepo,
        completionRepo,
        clock: () => today,
      )..watchHabit(id);
      addTearDown(cubit.close);

      final initial = await cubit.stream
          .firstWhere((s) => s is HabitDetailLoaded) as HabitDetailLoaded;
      expect(initial.stats.streaks.current, 2);
      expect(initial.stats.completedToday, isFalse);
      expect(initial.stats.heatmapWeeks, hasLength(12));

      await cubit.toggleTodayCompletion();

      final afterCheckIn = await cubit.stream.firstWhere(
        (s) => s is HabitDetailLoaded && s.stats.completedToday,
      ) as HabitDetailLoaded;
      expect(afterCheckIn.stats.streaks.current, 3);
      expect(afterCheckIn.stats.streaks.longest, 3);
      expect(afterCheckIn.stats.totalCompletions, 3);

      await cubit.delete();
      final afterDelete =
          await cubit.stream.firstWhere((s) => s is HabitDetailNotFound);
      expect(afterDelete, isA<HabitDetailNotFound>());
    });
  });

  group('TodayCubit live streaks & mini day grid', () {
    test('updates Today streak and 7-day strip live on toggle', () async {
      final today = DateTime(2026, 12, 13, 10, 0);
      final id = await habitRepo.createHabit(
        name: 'Stretch',
        scheduleMask: Schedule.everyDay,
      );
      await completionRepo.toggleCompletion(id, DateTime(2026, 12, 12));

      final todayCubit = TodayCubit(
        habitRepo,
        completionRepo,
        clock: () => today,
      )..watchToday();
      addTearDown(todayCubit.close);

      final todayBefore = await todayCubit.stream
          .firstWhere((s) => s is TodayLoaded) as TodayLoaded;
      expect(todayBefore.habits.single.currentStreak, 1);
      expect(todayBefore.habits.single.recentDays, hasLength(30));

      await todayCubit.toggleCompletion(id);

      final todayAfter = await todayCubit.stream.firstWhere(
        (s) => s is TodayLoaded && s.habits.single.isCompleted,
      ) as TodayLoaded;
      expect(todayAfter.habits.single.currentStreak, 2);
      expect(todayAfter.habits.single.recentDays.last.isToday, isTrue);
    });

    test('HabitDetailCubit toggles past dates and rejects future dates',
        () async {
      final today = DateTime(2026, 12, 22, 10, 0);
      final id = await habitRepo.createHabit(
        name: 'Journal',
        scheduleMask: Schedule.everyDay,
      );

      final detailCubit = HabitDetailCubit(
        habitRepo,
        completionRepo,
        clock: () => today,
      )..watchHabit(id);
      addTearDown(detailCubit.close);

      await detailCubit.stream.firstWhere((s) => s is HabitDetailLoaded);

      // Future dates are rejected.
      final futureOk = await detailCubit.toggleCompletionForDate(
        DateTime(2026, 12, 23),
      );
      expect(futureOk, isFalse);

      // Past dates can be toggled and update streaks immediately.
      final yesterdayOk = await detailCubit.toggleCompletionForDate(
        DateTime(2026, 12, 21),
      );
      expect(yesterdayOk, isTrue);

      final updated = await detailCubit.stream.firstWhere(
        (s) => s is HabitDetailLoaded && s.stats.totalCompletions == 1,
      ) as HabitDetailLoaded;
      expect(updated.stats.streaks.current, 1);
      expect(updated.completedDays, contains(DateTime(2026, 12, 21)));
    });
  });
}
