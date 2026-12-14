import 'package:flutter_test/flutter_test.dart';

import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/features/habits/data/models/habit_stats.dart';
import 'package:habit_tracker/features/habits/data/models/schedule.dart';

void main() {
  group('StreakCalculator.computeStreaks', () {
    test('returns zero for empty completions or empty schedule', () {
      final today = DateTime(2026, 12, 13);
      expect(
        StreakCalculator.computeStreaks(
          scheduleMask: Schedule.everyDay,
          completionDates: const [],
          today: today,
        ),
        StreakSummary.zero,
      );
      expect(
        StreakCalculator.computeStreaks(
          scheduleMask: 0,
          completionDates: [today],
          today: today,
        ),
        StreakSummary.zero,
      );
    });

    test('computes consecutive daily streak and preserves longest after a gap',
        () {
      // Old run of 4 days (Dec 1..4), gap on Dec 5..10, current run of 3 days
      // (Dec 11..13).
      final today = DateTime(2026, 12, 13);
      final dates = [
        DateTime(2026, 12, 1),
        DateTime(2026, 12, 2),
        DateTime(2026, 12, 3),
        DateTime(2026, 12, 4),
        DateTime(2026, 12, 11),
        DateTime(2026, 12, 12),
        DateTime(2026, 12, 13),
      ];

      final streaks = StreakCalculator.computeStreaks(
        scheduleMask: Schedule.everyDay,
        completionDates: dates,
        today: today,
      );

      expect(streaks.current, 3);
      expect(streaks.longest, 4);
    });

    test('preserves active streak when today is scheduled but not yet done',
        () {
      final today = DateTime(2026, 12, 13, 9, 0);
      final completedThroughYesterday = [
        DateTime(2026, 12, 11, 20, 0),
        DateTime(2026, 12, 12, 21, 0),
      ];

      final beforeTodayCheckIn = StreakCalculator.computeStreaks(
        scheduleMask: Schedule.everyDay,
        completionDates: completedThroughYesterday,
        today: today,
      );
      expect(beforeTodayCheckIn.current, 2);
      expect(beforeTodayCheckIn.longest, 2);

      // Once yesterday is also missed, current streak drops to 0.
      final nextDayWithoutCheckIn = StreakCalculator.computeStreaks(
        scheduleMask: Schedule.everyDay,
        completionDates: completedThroughYesterday,
        today: DateTime(2026, 12, 14),
      );
      expect(nextDayWithoutCheckIn.current, 0);
      expect(nextDayWithoutCheckIn.longest, 2);
    });

    test('carries streak across unscheduled rest days for weekly schedules',
        () {
      // 2026-12-07 is Monday, 12-09 Wed, 12-11 Fri, 12-13 Sun (rest day).
      final mask = Schedule.fromDays([
        DateTime.monday,
        DateTime.wednesday,
        DateTime.friday,
      ]);

      final streaks = StreakCalculator.computeStreaks(
        scheduleMask: mask,
        completionDates: [
          DateTime(2026, 12, 7),
          DateTime(2026, 12, 9),
          DateTime(2026, 12, 11),
        ],
        today: DateTime(2026, 12, 13),
      );

      expect(streaks.current, 3);
      expect(streaks.longest, 3);

      // Missing scheduled Wednesday (12-09) breaks the streak.
      final broken = StreakCalculator.computeStreaks(
        scheduleMask: mask,
        completionDates: [
          DateTime(2026, 12, 7),
          DateTime(2026, 12, 11),
        ],
        today: DateTime(2026, 12, 13),
      );
      expect(broken.current, 1);
      expect(broken.longest, 1);
    });

    test('handles DST fall-back weekend without duplicating calendar days', () {
      // Last Sunday of October 2026 (2026-10-25) is DST fall-back in Europe.
      final streaks = StreakCalculator.computeStreaks(
        scheduleMask: Schedule.everyDay,
        completionDates: [
          DateTime(2026, 10, 24),
          DateTime(2026, 10, 25),
          DateTime(2026, 10, 26),
        ],
        today: DateTime(2026, 10, 26),
      );
      expect(streaks.current, 3);
      expect(streaks.longest, 3);
    });
  });

  group('StreakCalculator windows & 12-week heatmap', () {
    test('clamps completion rate window to habit creation date', () {
      // Created 3 days ago (Dec 11), completed 2 of those 3 days.
      final createdAt = DateTime(2026, 12, 11, 10, 0);
      final today = DateTime(2026, 12, 13);
      final completed = {
        DateTime(2026, 12, 11),
        DateTime(2026, 12, 13),
      };

      final window90 = StreakCalculator.computeWindow(
        scheduleMask: Schedule.everyDay,
        completedDays: completed,
        createdAt: createdAt,
        today: today,
        windowDays: 90,
      );

      expect(window90.scheduled, 3);
      expect(window90.completed, 2);
      expect(window90.percentage, 67);
    });

    test('builds 12x7 Monday-to-Sunday heatmap with accurate cell states', () {
      // Wednesday 2026-12-09: current week runs Mon Dec 7 .. Sun Dec 13.
      final today = DateTime(2026, 12, 9);
      final createdAt = DateTime(2026, 12, 7);
      final completed = {DateTime(2026, 12, 7)};

      final weeks = StreakCalculator.buildHabitHeatmap(
        scheduleMask: Schedule.weekdays,
        completedDays: completed,
        createdAt: createdAt,
        today: today,
      );

      expect(weeks, hasLength(12));
      for (final col in weeks) {
        expect(col, hasLength(7));
        expect(col.first.date.weekday, DateTime.monday);
        expect(col.last.date.weekday, DateTime.sunday);
      }

      final currentWeek = weeks.last;
      // Monday Dec 7 -> completed
      expect(currentWeek[0].state, HeatmapCellState.completed);
      // Tuesday Dec 8 -> scheduled & not completed -> missed
      expect(currentWeek[1].state, HeatmapCellState.missed);
      // Wednesday Dec 9 -> today, scheduled & not completed -> missed + isToday
      expect(currentWeek[2].isToday, isTrue);
      expect(currentWeek[2].state, HeatmapCellState.missed);
      // Thursday Dec 10 .. Sunday Dec 13 -> future
      expect(currentWeek[3].state, HeatmapCellState.future);
      expect(currentWeek[6].state, HeatmapCellState.future);
      // Older week before creation -> beforeCreation
      expect(weeks.first.first.state, HeatmapCellState.beforeCreation);
    });

    test('computes aggregate insights across multiple active habits', () {
      final today = DateTime(2026, 12, 13);
      final created = DateTime(2026, 12, 11);

      final h1 = Habit(
        id: 1,
        name: 'Hydrate',
        icon: 'water_drop',
        color: 0xFF1B7A4E,
        scheduleMask: Schedule.everyDay,
        createdAt: created,
      );
      final h2 = Habit(
        id: 2,
        name: 'Read',
        icon: 'menu_book',
        color: 0xFF2F6FDE,
        scheduleMask: Schedule.everyDay,
        createdAt: created,
      );

      final completions = [
        Completion(
          id: 1,
          habitId: 1,
          date: DateTime(2026, 12, 11),
          completedAt: DateTime(2026, 12, 11),
        ),
        Completion(
          id: 2,
          habitId: 1,
          date: DateTime(2026, 12, 12),
          completedAt: DateTime(2026, 12, 12),
        ),
        Completion(
          id: 3,
          habitId: 1,
          date: DateTime(2026, 12, 13),
          completedAt: DateTime(2026, 12, 13),
        ),
        Completion(
          id: 4,
          habitId: 2,
          date: DateTime(2026, 12, 13),
          completedAt: DateTime(2026, 12, 13),
        ),
      ];

      final insights = StreakCalculator.computeAggregateInsights(
        activeHabits: [h2, h1],
        completions: completions,
        today: today,
      );

      expect(insights.bestActiveStreak, 3);
      expect(insights.totalCompletions, 4);
      // 2 habits * 3 active days = 6 scheduled; 4 completed.
      expect(insights.last7Days.scheduled, 6);
      expect(insights.last7Days.completed, 4);
      // Sorted by current streak descending: Hydrate (3) before Read (1).
      expect(insights.habitSummaries.first.habit.id, 1);
      expect(insights.habitSummaries.last.habit.id, 2);
      // Today (Sun Dec 13, last row of last week): 2 of 2 completed -> level 4.
      expect(insights.heatmapWeeks.last.last.intensityLevel, 4);
    });
  });
}
