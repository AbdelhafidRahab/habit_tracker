import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/features/habits/data/models/schedule.dart';

/// Current and all-time best streak counts for a habit.
final class StreakSummary {
  const StreakSummary({
    required this.current,
    required this.longest,
  });

  static const StreakSummary zero = StreakSummary(current: 0, longest: 0);

  /// Consecutive scheduled completions leading up to today.
  final int current;

  /// Highest consecutive streak ever recorded for this habit.
  final int longest;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StreakSummary &&
          other.current == current &&
          other.longest == longest;

  @override
  int get hashCode => Object.hash(current, longest);

  @override
  String toString() => 'StreakSummary(current: $current, longest: $longest)';
}

/// Completion rate over a trailing window of [windowDays] calendar days.
final class CompletionWindow {
  const CompletionWindow({
    required this.windowDays,
    required this.completed,
    required this.scheduled,
  });

  /// Trailing calendar window length (for example `7`, `30`, or `90`).
  final int windowDays;

  /// Scheduled occurrences completed within the window.
  final int completed;

  /// Total scheduled occurrences within the active portion of the window.
  final int scheduled;

  /// Ratio in `0.0..1.0`. Returns `0.0` when nothing was scheduled.
  double get rate =>
      scheduled == 0 ? 0.0 : (completed / scheduled).clamp(0.0, 1.0);

  /// Rounded whole-number percentage (`0..100`).
  int get percentage => (rate * 100).round();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CompletionWindow &&
          other.windowDays == windowDays &&
          other.completed == completed &&
          other.scheduled == scheduled;

  @override
  int get hashCode => Object.hash(windowDays, completed, scheduled);
}

/// Visual state of a single day cell in a per-habit calendar heatmap.
enum HeatmapCellState {
  /// Day lies after today in the current calendar week.
  future,

  /// Day precedes the habit's creation date and has no completion.
  beforeCreation,

  /// Habit was not scheduled on this weekday and was not completed.
  unscheduled,

  /// Habit was scheduled on this day (`<= today`) and not completed.
  missed,

  /// Habit was completed on this day.
  completed,
}

/// One day cell inside a 12-week per-habit calendar heatmap.
final class HabitHeatmapCell {
  const HabitHeatmapCell({
    required this.date,
    required this.state,
    required this.isToday,
  });

  final DateTime date;
  final HeatmapCellState state;
  final bool isToday;
}

/// Complete analytics snapshot for a single habit as of [today].
final class HabitStats {
  const HabitStats({
    required this.today,
    required this.streaks,
    required this.totalCompletions,
    required this.completedToday,
    required this.scheduledToday,
    required this.last7Days,
    required this.last30Days,
    required this.last90Days,
    required this.heatmapWeeks,
  });

  final DateTime today;
  final StreakSummary streaks;
  final int totalCompletions;
  final bool completedToday;
  final bool scheduledToday;
  final CompletionWindow last7Days;
  final CompletionWindow last30Days;
  final CompletionWindow last90Days;

  /// Columns of 7 days (Monday → Sunday), oldest week first.
  final List<List<HabitHeatmapCell>> heatmapWeeks;
}

/// One day cell inside the aggregate multi-habit activity heatmap.
final class AggregateHeatmapCell {
  const AggregateHeatmapCell({
    required this.date,
    required this.completedCount,
    required this.scheduledCount,
    required this.isFuture,
    required this.isToday,
  });

  final DateTime date;
  final int completedCount;
  final int scheduledCount;
  final bool isFuture;
  final bool isToday;

  /// Discrete intensity bucket `0..4` for coloring the heatmap cell.
  int get intensityLevel {
    if (isFuture || completedCount <= 0) return 0;
    if (scheduledCount <= 0) return 2;
    final ratio = (completedCount / scheduledCount).clamp(0.0, 1.0);
    if (ratio >= 1.0) return 4;
    if (ratio >= 0.67) return 3;
    if (ratio >= 0.34) return 2;
    return 1;
  }
}

/// Per-habit summary row displayed inside the global Insights overview.
final class HabitInsightItem {
  const HabitInsightItem({
    required this.habit,
    required this.streaks,
    required this.last30Days,
    required this.totalCompletions,
  });

  final Habit habit;
  final StreakSummary streaks;
  final CompletionWindow last30Days;
  final int totalCompletions;
}

/// Aggregate analytics across all active habits as of [today].
final class AggregateInsights {
  const AggregateInsights({
    required this.today,
    required this.totalCompletions,
    required this.bestActiveStreak,
    required this.last7Days,
    required this.last30Days,
    required this.last90Days,
    required this.heatmapWeeks,
    required this.habitSummaries,
  });

  final DateTime today;
  final int totalCompletions;
  final int bestActiveStreak;
  final CompletionWindow last7Days;
  final CompletionWindow last30Days;
  final CompletionWindow last90Days;

  /// Columns of 7 days (Monday → Sunday), oldest week first.
  final List<List<AggregateHeatmapCell>> heatmapWeeks;

  /// Active habits sorted by current streak (descending), then 30-day rate.
  final List<HabitInsightItem> habitSummaries;
}

/// Pure, schedule-aware calculations for streaks, completion rates, and
/// 12-week calendar heatmaps.
///
/// All calendar arithmetic uses `DateTime(year, month, day + offset)` rather
/// than `Duration(days: ...)` so Daylight Saving Time transitions never shift
/// a calendar day.
abstract final class StreakCalculator {
  /// Default number of week columns rendered in calendar heatmaps.
  static const int defaultHeatmapWeeks = 12;

  /// Strips time-of-day components to local midnight.
  static DateTime normalizeDate(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  /// Shifts a normalized calendar [day] by [offsetDays] calendar days.
  static DateTime addDays(DateTime day, int offsetDays) =>
      DateTime(day.year, day.month, day.day + offsetDays);

  /// Computes current and longest streaks for a habit with [scheduleMask].
  ///
  /// Rules:
  /// - Scheduled days in the past (`< today`) that were missed reset the
  ///   streak to `0`.
  /// - Unscheduled rest days never break a streak.
  /// - If `today` is scheduled and not yet completed, the streak built up
  ///   through yesterday remains intact until midnight passes; checking off
  ///   `today` immediately increments it by `1`.
  static StreakSummary computeStreaks({
    required int scheduleMask,
    required Iterable<DateTime> completionDates,
    required DateTime today,
  }) {
    if (scheduleMask == 0) return StreakSummary.zero;

    final normalizedToday = normalizeDate(today);
    final completed = <DateTime>{};
    DateTime? earliest;

    for (final raw in completionDates) {
      final day = normalizeDate(raw);
      if (day.isAfter(normalizedToday)) continue;
      completed.add(day);
      if (earliest == null || day.isBefore(earliest)) {
        earliest = day;
      }
    }

    if (completed.isEmpty || earliest == null) {
      return StreakSummary.zero;
    }

    var running = 0;
    var longest = 0;

    for (var day = earliest;
        !day.isAfter(normalizedToday);
        day = addDays(day, 1)) {
      if (completed.contains(day)) {
        running += 1;
        if (running > longest) longest = running;
      } else if (Schedule.isScheduledOn(scheduleMask, day.weekday)) {
        // Today is still in progress — only past missed days break the streak.
        if (day.isBefore(normalizedToday)) {
          running = 0;
        }
      }
    }

    return StreakSummary(current: running, longest: longest);
  }

  /// Computes the scheduled completion rate over a trailing [windowDays]
  /// window ending on [today] (inclusive).
  ///
  /// The window start is clamped to [createdAt] (or any earlier completion) so
  /// newly created habits are not penalized for days before they existed.
  static CompletionWindow computeWindow({
    required int scheduleMask,
    required Set<DateTime> completedDays,
    required DateTime createdAt,
    required DateTime today,
    required int windowDays,
  }) {
    assert(windowDays >= 1, 'windowDays must be at least 1');
    final normalizedToday = normalizeDate(today);
    final rawStart = addDays(normalizedToday, -(windowDays - 1));

    var activeSince = normalizeDate(createdAt);
    for (final day in completedDays) {
      if (day.isBefore(activeSince)) activeSince = day;
    }

    if (activeSince.isAfter(normalizedToday)) {
      return CompletionWindow(
        windowDays: windowDays,
        completed: 0,
        scheduled: 0,
      );
    }

    final start = rawStart.isBefore(activeSince) ? activeSince : rawStart;
    var scheduled = 0;
    var completed = 0;

    for (var day = start;
        !day.isAfter(normalizedToday);
        day = addDays(day, 1)) {
      if (Schedule.isScheduledOn(scheduleMask, day.weekday)) {
        scheduled += 1;
        if (completedDays.contains(day)) {
          completed += 1;
        }
      }
    }

    return CompletionWindow(
      windowDays: windowDays,
      completed: completed,
      scheduled: scheduled,
    );
  }

  /// Builds a [weeks]-column calendar heatmap starting each week on
  /// [firstDayOfWeek] (`1` = Monday … `7` = Sunday) and ending on [today]'s
  /// week.
  static List<List<HabitHeatmapCell>> buildHabitHeatmap({
    required int scheduleMask,
    required Set<DateTime> completedDays,
    required DateTime createdAt,
    required DateTime today,
    int weeks = defaultHeatmapWeeks,
    int firstDayOfWeek = DateTime.monday,
  }) {
    assert(weeks >= 1, 'weeks must be at least 1');
    final normalizedToday = normalizeDate(today);
    final offsetFromWeekStart =
        (normalizedToday.weekday - firstDayOfWeek + 7) % 7;
    final currentWeekStart = addDays(normalizedToday, -offsetFromWeekStart);
    final startDay = addDays(currentWeekStart, -7 * (weeks - 1));
    final endDay = addDays(currentWeekStart, 6);

    return buildHabitHeatmapForRange(
      scheduleMask: scheduleMask,
      completedDays: completedDays,
      createdAt: createdAt,
      today: normalizedToday,
      rangeStart: startDay,
      rangeEnd: endDay,
      firstDayOfWeek: firstDayOfWeek,
    );
  }

  /// Builds a calendar heatmap spanning [rangeStart]..[rangeEnd], aligned to
  /// whole weeks starting on [firstDayOfWeek].
  static List<List<HabitHeatmapCell>> buildHabitHeatmapForRange({
    required int scheduleMask,
    required Set<DateTime> completedDays,
    required DateTime createdAt,
    required DateTime today,
    required DateTime rangeStart,
    required DateTime rangeEnd,
    int firstDayOfWeek = DateTime.monday,
  }) {
    final normalizedToday = normalizeDate(today);
    final createdDay = normalizeDate(createdAt);
    final rawStart = normalizeDate(rangeStart);
    final rawEnd = normalizeDate(rangeEnd);
    final effectiveEnd = rawEnd.isBefore(rawStart) ? rawStart : rawEnd;

    final startOffset = (rawStart.weekday - firstDayOfWeek + 7) % 7;
    final alignedStart = addDays(rawStart, -startOffset);
    final endOffset = 6 - ((effectiveEnd.weekday - firstDayOfWeek + 7) % 7);
    final alignedEnd = addDays(effectiveEnd, endOffset);

    final totalDays =
        DateTime.utc(alignedEnd.year, alignedEnd.month, alignedEnd.day)
                .difference(
                  DateTime.utc(
                    alignedStart.year,
                    alignedStart.month,
                    alignedStart.day,
                  ),
                )
                .inDays +
            1;
    final weekCount = (totalDays / 7).ceil().clamp(1, 520);

    return [
      for (var week = 0; week < weekCount; week++)
        [
          for (var weekdayOffset = 0; weekdayOffset < 7; weekdayOffset++)
            _buildHabitCell(
              date: addDays(alignedStart, week * 7 + weekdayOffset),
              scheduleMask: scheduleMask,
              completedDays: completedDays,
              createdDay: createdDay,
              today: normalizedToday,
            ),
        ],
    ];
  }

  /// Builds a complete [HabitStats] snapshot for [habit].
  static HabitStats computeHabitStats({
    required Habit habit,
    required Iterable<Completion> completions,
    required DateTime today,
    int heatmapWeeks = defaultHeatmapWeeks,
    int firstDayOfWeek = DateTime.monday,
  }) {
    final normalizedToday = normalizeDate(today);
    final completedDays = {
      for (final c in completions) normalizeDate(c.date),
    };

    final streaks = computeStreaks(
      scheduleMask: habit.scheduleMask,
      completionDates: completedDays,
      today: normalizedToday,
    );

    return HabitStats(
      today: normalizedToday,
      streaks: streaks,
      totalCompletions: completedDays.length,
      completedToday: completedDays.contains(normalizedToday),
      scheduledToday: Schedule.isScheduledOn(
        habit.scheduleMask,
        normalizedToday.weekday,
      ),
      last7Days: computeWindow(
        scheduleMask: habit.scheduleMask,
        completedDays: completedDays,
        createdAt: habit.createdAt,
        today: normalizedToday,
        windowDays: 7,
      ),
      last30Days: computeWindow(
        scheduleMask: habit.scheduleMask,
        completedDays: completedDays,
        createdAt: habit.createdAt,
        today: normalizedToday,
        windowDays: 30,
      ),
      last90Days: computeWindow(
        scheduleMask: habit.scheduleMask,
        completedDays: completedDays,
        createdAt: habit.createdAt,
        today: normalizedToday,
        windowDays: 90,
      ),
      heatmapWeeks: buildHabitHeatmap(
        scheduleMask: habit.scheduleMask,
        completedDays: completedDays,
        createdAt: habit.createdAt,
        today: normalizedToday,
        weeks: heatmapWeeks,
        firstDayOfWeek: firstDayOfWeek,
      ),
    );
  }

  /// Computes aggregate insights across all [activeHabits].
  static AggregateInsights computeAggregateInsights({
    required List<Habit> activeHabits,
    required Iterable<Completion> completions,
    required DateTime today,
    int heatmapWeeks = defaultHeatmapWeeks,
    int firstDayOfWeek = DateTime.monday,
  }) {
    final normalizedToday = normalizeDate(today);
    final activeIds = {for (final h in activeHabits) h.id};

    final byHabit = <int, Set<DateTime>>{
      for (final h in activeHabits) h.id: <DateTime>{},
    };
    for (final c in completions) {
      if (activeIds.contains(c.habitId)) {
        byHabit[c.habitId]!.add(normalizeDate(c.date));
      }
    }

    var totalCompletions = 0;
    var bestActiveStreak = 0;
    var completed7 = 0;
    var scheduled7 = 0;
    var completed30 = 0;
    var scheduled30 = 0;
    var completed90 = 0;
    var scheduled90 = 0;

    final summaries = <HabitInsightItem>[];
    final activeSinceByHabit = <int, DateTime>{};

    for (final habit in activeHabits) {
      final days = byHabit[habit.id]!;
      totalCompletions += days.length;

      var activeSince = normalizeDate(habit.createdAt);
      for (final d in days) {
        if (d.isBefore(activeSince)) activeSince = d;
      }
      activeSinceByHabit[habit.id] = activeSince;

      final streaks = computeStreaks(
        scheduleMask: habit.scheduleMask,
        completionDates: days,
        today: normalizedToday,
      );
      if (streaks.current > bestActiveStreak) {
        bestActiveStreak = streaks.current;
      }

      final w7 = computeWindow(
        scheduleMask: habit.scheduleMask,
        completedDays: days,
        createdAt: habit.createdAt,
        today: normalizedToday,
        windowDays: 7,
      );
      final w30 = computeWindow(
        scheduleMask: habit.scheduleMask,
        completedDays: days,
        createdAt: habit.createdAt,
        today: normalizedToday,
        windowDays: 30,
      );
      final w90 = computeWindow(
        scheduleMask: habit.scheduleMask,
        completedDays: days,
        createdAt: habit.createdAt,
        today: normalizedToday,
        windowDays: 90,
      );

      completed7 += w7.completed;
      scheduled7 += w7.scheduled;
      completed30 += w30.completed;
      scheduled30 += w30.scheduled;
      completed90 += w90.completed;
      scheduled90 += w90.scheduled;

      summaries.add(
        HabitInsightItem(
          habit: habit,
          streaks: streaks,
          last30Days: w30,
          totalCompletions: days.length,
        ),
      );
    }

    summaries.sort((a, b) {
      final byStreak = b.streaks.current.compareTo(a.streaks.current);
      if (byStreak != 0) return byStreak;
      final byRate = b.last30Days.rate.compareTo(a.last30Days.rate);
      if (byRate != 0) return byRate;
      return a.habit.id.compareTo(b.habit.id);
    });

    final offsetFromWeekStart =
        (normalizedToday.weekday - firstDayOfWeek + 7) % 7;
    final currentWeekStart = addDays(normalizedToday, -offsetFromWeekStart);
    final startDay = addDays(currentWeekStart, -7 * (heatmapWeeks - 1));

    final weeks = <List<AggregateHeatmapCell>>[
      for (var week = 0; week < heatmapWeeks; week++)
        [
          for (var offset = 0; offset < 7; offset++)
            _buildAggregateCell(
              date: addDays(startDay, week * 7 + offset),
              activeHabits: activeHabits,
              byHabit: byHabit,
              activeSinceByHabit: activeSinceByHabit,
              today: normalizedToday,
            ),
        ],
    ];

    return AggregateInsights(
      today: normalizedToday,
      totalCompletions: totalCompletions,
      bestActiveStreak: bestActiveStreak,
      last7Days: CompletionWindow(
        windowDays: 7,
        completed: completed7,
        scheduled: scheduled7,
      ),
      last30Days: CompletionWindow(
        windowDays: 30,
        completed: completed30,
        scheduled: scheduled30,
      ),
      last90Days: CompletionWindow(
        windowDays: 90,
        completed: completed90,
        scheduled: scheduled90,
      ),
      heatmapWeeks: weeks,
      habitSummaries: summaries,
    );
  }

  static HabitHeatmapCell _buildHabitCell({
    required DateTime date,
    required int scheduleMask,
    required Set<DateTime> completedDays,
    required DateTime createdDay,
    required DateTime today,
  }) {
    final isToday = date == today;
    if (date.isAfter(today)) {
      return HabitHeatmapCell(
        date: date,
        state: HeatmapCellState.future,
        isToday: false,
      );
    }
    if (completedDays.contains(date)) {
      return HabitHeatmapCell(
        date: date,
        state: HeatmapCellState.completed,
        isToday: isToday,
      );
    }
    if (date.isBefore(createdDay)) {
      return HabitHeatmapCell(
        date: date,
        state: HeatmapCellState.beforeCreation,
        isToday: isToday,
      );
    }
    final isScheduled = Schedule.isScheduledOn(scheduleMask, date.weekday);
    return HabitHeatmapCell(
      date: date,
      state: isScheduled
          ? HeatmapCellState.missed
          : HeatmapCellState.unscheduled,
      isToday: isToday,
    );
  }

  static AggregateHeatmapCell _buildAggregateCell({
    required DateTime date,
    required List<Habit> activeHabits,
    required Map<int, Set<DateTime>> byHabit,
    required Map<int, DateTime> activeSinceByHabit,
    required DateTime today,
  }) {
    final isFuture = date.isAfter(today);
    final isToday = date == today;
    if (isFuture) {
      return AggregateHeatmapCell(
        date: date,
        completedCount: 0,
        scheduledCount: 0,
        isFuture: true,
        isToday: false,
      );
    }

    var completedCount = 0;
    var scheduledCount = 0;
    for (final habit in activeHabits) {
      final days = byHabit[habit.id]!;
      final didComplete = days.contains(date);
      if (didComplete) completedCount += 1;

      final activeSince = activeSinceByHabit[habit.id]!;
      if (!date.isBefore(activeSince) &&
          Schedule.isScheduledOn(habit.scheduleMask, date.weekday)) {
        scheduledCount += 1;
      }
    }

    return AggregateHeatmapCell(
      date: date,
      completedCount: completedCount,
      scheduledCount: scheduledCount,
      isFuture: false,
      isToday: isToday,
    );
  }
}
