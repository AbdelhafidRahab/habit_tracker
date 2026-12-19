/// Utilities for working with weekly schedule bitmasks.
///
/// Each bit represents a day of the week, aligned with Dart's
/// [DateTime.monday] (1) through [DateTime.sunday] (7):
///
/// | Bit | Decimal | Day       |
/// | --- | ------- | --------- |
/// |  0  |    1    | Monday    |
/// |  1  |    2    | Tuesday   |
/// |  2  |    4    | Wednesday |
/// |  3  |    8    | Thursday  |
/// |  4  |   16    | Friday    |
/// |  5  |   32    | Saturday  |
/// |  6  |   64    | Sunday    |
///
/// A mask of `0x7F` (127) means every day.
abstract final class Schedule {
  // ── Individual day constants ──────────────────────────────────────

  static const int monday = 1 << 0;
  static const int tuesday = 1 << 1;
  static const int wednesday = 1 << 2;
  static const int thursday = 1 << 3;
  static const int friday = 1 << 4;
  static const int saturday = 1 << 5;
  static const int sunday = 1 << 6;

  // ── Preset groups ────────────────────────────────────────────────

  static const int everyDay = 0x7F;
  static const int weekdays = monday | tuesday | wednesday | thursday | friday;
  static const int weekends = saturday | sunday;

  // ── Query helpers ────────────────────────────────────────────────

  /// Whether [mask] includes the given [weekday] (1 = Monday … 7 = Sunday).
  static bool isScheduledOn(int mask, int weekday) {
    assert(weekday >= 1 && weekday <= 7, 'weekday must be 1 (Mon) – 7 (Sun)');
    return (mask & (1 << (weekday - 1))) != 0;
  }

  /// Returns the [DateTime] weekday indices (1–7) that are active in [mask].
  static List<int> activeDays(int mask) =>
      [for (int d = 1; d <= 7; d++) if (isScheduledOn(mask, d)) d];

  /// Returns the total number of active days in [mask].
  static int activeDayCount(int mask) => activeDays(mask).length;

  // ── Builder helpers ──────────────────────────────────────────────

  /// Builds a bitmask from a list of [DateTime] weekday indices (1–7).
  static int fromDays(List<int> days) {
    int mask = 0;
    for (final d in days) {
      assert(d >= 1 && d <= 7, 'day must be 1 (Mon) – 7 (Sun)');
      mask |= 1 << (d - 1);
    }
    return mask;
  }

  /// Human-readable label for a schedule mask (e.g. "Every day", "Weekdays",
  /// "Mon, Wed, Fri"). Pass [weekendMask] to honor custom weekend settings.
  static String label(int mask, {int weekendMask = weekends}) {
    if (mask == everyDay) return 'Every day';
    final effectiveWeekdays = everyDay & ~weekendMask;
    if (weekendMask > 0 && weekendMask < everyDay) {
      if (mask == effectiveWeekdays) return 'Weekdays';
      if (mask == weekendMask) return 'Weekends';
    } else {
      if (mask == weekdays) return 'Weekdays';
      if (mask == weekends) return 'Weekends';
    }

    const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final active = activeDays(mask);
    return active.map((d) => dayNames[d - 1]).join(', ');
  }
}
