import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/features/habits/data/models/schedule.dart';
import 'package:habit_tracker/features/habits/data/repos/completion_repository.dart';
import 'package:habit_tracker/features/habits/data/repos/habit_repository.dart';
import 'package:habit_tracker/features/habits/logic/cubit/habit_form_cubit.dart';
import 'package:habit_tracker/features/habits/logic/cubit/habit_list_cubit.dart';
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

  group('HabitFormCubit', () {
    test('reveals validation errors when saving invalid input', () async {
      final cubit = HabitFormCubit(habitRepo);
      addTearDown(cubit.close);

      await cubit.load();
      await cubit.save();

      expect(cubit.state.showValidation, isTrue);
      expect(cubit.state.nameError, isNotNull);
      expect(cubit.state.status, HabitFormStatus.ready);
    });

    test('creates and edits habits with weekly schedule bitmasks', () async {
      final createCubit = HabitFormCubit(habitRepo);
      addTearDown(createCubit.close);

      await createCubit.load();
      createCubit
        ..nameChanged('  Morning Run  ')
        ..iconChanged('directions_run')
        ..scheduleChanged(Schedule.weekdays);
      await createCubit.save();

      expect(createCubit.state.status, HabitFormStatus.saved);

      final habits = await habitRepo.watchActiveHabits().first;
      expect(habits, hasLength(1));
      expect(habits.single.name, 'Morning Run');
      expect(habits.single.icon, 'directions_run');
      expect(habits.single.scheduleMask, Schedule.weekdays);

      final editCubit = HabitFormCubit(habitRepo);
      addTearDown(editCubit.close);

      await editCubit.load(habitId: habits.single.id);
      expect(editCubit.state.isEditing, isTrue);
      editCubit.dayToggled(DateTime.saturday);
      await editCubit.save();
      expect(editCubit.state.status, HabitFormStatus.saved);

      final updated = await habitRepo.getHabitById(habits.single.id);
      expect(
        Schedule.isScheduledOn(updated!.scheduleMask, DateTime.saturday),
        isTrue,
      );
    });

    test('emits notFound when loading a missing habit id', () async {
      final cubit = HabitFormCubit(habitRepo);
      addTearDown(cubit.close);

      await cubit.load(habitId: 9999);
      expect(cubit.state.status, HabitFormStatus.notFound);
    });
  });

  group('HabitListCubit', () {
    test('separates active and archived habits', () async {
      final id = await habitRepo.createHabit(name: 'Journal');

      final activeCubit = HabitListCubit(
        habitRepo,
        filter: HabitListFilter.active,
      )..watchHabits();
      final archivedCubit = HabitListCubit(
        habitRepo,
        filter: HabitListFilter.archived,
      )..watchHabits();
      addTearDown(activeCubit.close);
      addTearDown(archivedCubit.close);

      final initialActive = await activeCubit.stream
          .firstWhere((s) => s is HabitListLoaded) as HabitListLoaded;
      expect(initialActive.habits.map((h) => h.id), [id]);

      await activeCubit.archive(id);

      final archivedLoaded = await archivedCubit.stream
          .firstWhere(
            (s) => s is HabitListLoaded && s.habits.isNotEmpty,
          ) as HabitListLoaded;
      expect(archivedLoaded.habits.map((h) => h.id), [id]);
    });
  });

  group('TodayCubit', () {
    test('filters habits by weekday and toggles today completions', () async {
      // 2026-12-07 is a Monday.
      final monday = DateTime(2026, 12, 7, 10, 0);
      final weekdayHabitId = await habitRepo.createHabit(
        name: 'Code review',
        scheduleMask: Schedule.weekdays,
      );
      await habitRepo.createHabit(
        name: 'Long hike',
        scheduleMask: Schedule.weekends,
      );

      final cubit = TodayCubit(
        habitRepo,
        completionRepo,
        clock: () => monday,
      )..watchToday();
      addTearDown(cubit.close);

      final initial = await cubit.stream
          .firstWhere((s) => s is TodayLoaded) as TodayLoaded;
      expect(initial.hasActiveHabits, isTrue);
      expect(initial.habits.map((h) => h.habit.id), [weekdayHabitId]);
      expect(initial.habits.single.isCompleted, isFalse);

      await cubit.toggleCompletion(weekdayHabitId);

      final completed = await cubit.stream.firstWhere(
        (s) => s is TodayLoaded && s.habits.single.isCompleted,
      ) as TodayLoaded;
      expect(completed.habits.single.isCompleted, isTrue);

      await cubit.toggleCompletion(weekdayHabitId);

      final undone = await cubit.stream.firstWhere(
        (s) => s is TodayLoaded && !s.habits.single.isCompleted,
      ) as TodayLoaded;
      expect(undone.habits.single.isCompleted, isFalse);
    });

    test('navigates to previous days, backfills check-ins, and clamps future dates',
        () async {
      // Tuesday 2026-12-22
      final tuesday = DateTime(2026, 12, 22, 10, 0);
      final habitId = await habitRepo.createHabit(
        name: 'Read',
        scheduleMask: Schedule.everyDay,
      );

      final cubit = TodayCubit(
        habitRepo,
        completionRepo,
        clock: () => tuesday,
      )..watchToday();
      addTearDown(cubit.close);

      await cubit.stream.firstWhere((s) => s is TodayLoaded);
      expect(cubit.isViewingToday, isTrue);

      // Trying to advance past today stays on today.
      cubit.nextDay();
      expect(cubit.isViewingToday, isTrue);

      // Navigate to yesterday (Monday 2026-12-21) and check off the habit.
      cubit.previousDay();
      final yesterdayState = cubit.state as TodayLoaded;
      expect(yesterdayState.date, DateTime(2026, 12, 21));
      expect(cubit.isViewingToday, isFalse);
      expect(yesterdayState.habits.single.isCompleted, isFalse);

      final ok = await cubit.toggleCompletion(habitId);
      expect(ok, isTrue);

      final checkedYesterday = await cubit.stream.firstWhere(
        (s) => s is TodayLoaded && s.habits.single.isCompleted,
      ) as TodayLoaded;
      expect(checkedYesterday.date, DateTime(2026, 12, 21));
      expect(checkedYesterday.habits.single.currentStreak, 1);

      // Jump back to today: today is still unchecked, while the live streak reflects yesterday.
      cubit.goToToday();
      final backToday = cubit.state as TodayLoaded;
      expect(backToday.date, DateTime(2026, 12, 22));
      expect(cubit.isViewingToday, isTrue);
      expect(backToday.habits.single.isCompleted, isFalse);
      expect(backToday.habits.single.currentStreak, 1);
    });
  });
}
