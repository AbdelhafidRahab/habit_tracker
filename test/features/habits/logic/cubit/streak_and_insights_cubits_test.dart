import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/features/habits/data/models/schedule.dart';
import 'package:habit_tracker/features/habits/data/repos/completion_repository.dart';
import 'package:habit_tracker/features/habits/data/repos/habit_repository.dart';
import 'package:habit_tracker/features/habits/logic/cubit/habit_detail_cubit.dart';
import 'package:habit_tracker/features/insights/logic/cubit/insights_cubit.dart';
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
      final afterDelete = await cubit.stream
          .firstWhere((s) => s is HabitDetailNotFound);
      expect(afterDelete, isA<HabitDetailNotFound>());
    });
  });

  group('InsightsCubit & TodayCubit live streaks', () {
    test('aggregates completion rates and updates Today streak live', () async {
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
      final insightsCubit = InsightsCubit(
        habitRepo,
        completionRepo,
        clock: () => today,
      )..watchInsights();
      addTearDown(todayCubit.close);
      addTearDown(insightsCubit.close);

      final todayBefore = await todayCubit.stream
          .firstWhere((s) => s is TodayLoaded) as TodayLoaded;
      expect(todayBefore.habits.single.currentStreak, 1);

      final insightsFuture = insightsCubit.stream.firstWhere(
        (s) => s is InsightsLoaded && s.insights.bestActiveStreak == 2,
      );
      await todayCubit.toggleCompletion(id);

      final todayAfter = await todayCubit.stream.firstWhere(
        (s) => s is TodayLoaded && s.habits.single.isCompleted,
      ) as TodayLoaded;
      expect(todayAfter.habits.single.currentStreak, 2);

      final insightsLoaded = await insightsFuture as InsightsLoaded;
      expect(insightsLoaded.hasActiveHabits, isTrue);
      expect(insightsLoaded.insights.totalCompletions, 2);
      expect(insightsLoaded.insights.heatmapWeeks, hasLength(12));
    });
  });
}
