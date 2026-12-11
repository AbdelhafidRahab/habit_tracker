import 'package:flutter_test/flutter_test.dart';

import 'package:habit_tracker/features/habits/data/models/schedule.dart';

void main() {
  group('Schedule bitmask', () {
    test('everyDay mask activates all 7 days', () {
      expect(Schedule.activeDays(Schedule.everyDay), [1, 2, 3, 4, 5, 6, 7]);
      expect(Schedule.activeDayCount(Schedule.everyDay), 7);
    });

    test('weekdays mask activates Mon–Fri only', () {
      expect(Schedule.activeDays(Schedule.weekdays), [1, 2, 3, 4, 5]);
      expect(Schedule.activeDayCount(Schedule.weekdays), 5);
    });

    test('weekends mask activates Sat–Sun only', () {
      expect(Schedule.activeDays(Schedule.weekends), [6, 7]);
      expect(Schedule.activeDayCount(Schedule.weekends), 2);
    });

    test('individual day constants map to correct weekday', () {
      expect(Schedule.isScheduledOn(Schedule.monday, DateTime.monday), true);
      expect(Schedule.isScheduledOn(Schedule.monday, DateTime.tuesday), false);
      expect(Schedule.isScheduledOn(Schedule.sunday, DateTime.sunday), true);
      expect(Schedule.isScheduledOn(Schedule.friday, DateTime.friday), true);
    });

    test('fromDays builds correct mask', () {
      final mask =
          Schedule.fromDays([DateTime.monday, DateTime.wednesday, DateTime.friday]);
      expect(mask, Schedule.monday | Schedule.wednesday | Schedule.friday);
      expect(Schedule.isScheduledOn(mask, DateTime.monday), true);
      expect(Schedule.isScheduledOn(mask, DateTime.tuesday), false);
      expect(Schedule.isScheduledOn(mask, DateTime.wednesday), true);
      expect(Schedule.isScheduledOn(mask, DateTime.thursday), false);
      expect(Schedule.isScheduledOn(mask, DateTime.friday), true);
    });

    test('fromDays with empty list returns zero (no days)', () {
      expect(Schedule.fromDays([]), 0);
      expect(Schedule.activeDayCount(0), 0);
    });

    test('label returns readable descriptions', () {
      expect(Schedule.label(Schedule.everyDay), 'Every day');
      expect(Schedule.label(Schedule.weekdays), 'Weekdays');
      expect(Schedule.label(Schedule.weekends), 'Weekends');
      expect(
        Schedule.label(Schedule.monday | Schedule.wednesday | Schedule.friday),
        'Mon, Wed, Fri',
      );
      expect(Schedule.label(Schedule.sunday), 'Sun');
    });
  });
}
