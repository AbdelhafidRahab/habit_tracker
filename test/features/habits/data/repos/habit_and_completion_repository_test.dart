import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/features/habits/data/models/schedule.dart';
import 'package:habit_tracker/features/habits/data/repos/completion_repository.dart';
import 'package:habit_tracker/features/habits/data/repos/habit_repository.dart';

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

  group('HabitRepository & CompletionRepository', () {
    test('creates, updates, and queries habits reactively', () async {
      final id = await habitRepo.createHabit(
        name: 'Read 20 pages',
        icon: 'menu_book',
        color: 0xFF2F6FDE,
        scheduleMask: Schedule.weekdays,
      );

      final created = await habitRepo.getHabitById(id);
      expect(created, isNotNull);
      expect(created!.name, 'Read 20 pages');
      expect(created.icon, 'menu_book');
      expect(created.color, 0xFF2F6FDE);
      expect(created.scheduleMask, Schedule.weekdays);
      expect(created.archivedAt, isNull);

      await habitRepo.updateHabitDetails(
        id,
        name: 'Read 30 pages',
        icon: 'school',
        color: 0xFF8E4EC6,
        scheduleMask: Schedule.everyDay,
      );

      final updated = await habitRepo.getHabitById(id);
      expect(updated!.name, 'Read 30 pages');
      expect(updated.icon, 'school');
      expect(updated.scheduleMask, Schedule.everyDay);
    });

    test('toggles completion and undoes on same calendar day', () async {
      final id = await habitRepo.createHabit(name: 'Hydrate');
      final morning = DateTime(2026, 12, 11, 8, 15);
      final evening = DateTime(2026, 12, 11, 21, 45);

      final markedDone = await completionRepo.toggleCompletion(id, morning);
      expect(markedDone, isTrue);

      final afterComplete =
          await completionRepo.watchCompletionsForDate(evening).first;
      expect(afterComplete.map((c) => c.habitId), [id]);

      final undone = await completionRepo.toggleCompletion(id, evening);
      expect(undone, isFalse);

      final afterUndo =
          await completionRepo.watchCompletionsForDate(morning).first;
      expect(afterUndo, isEmpty);
    });

    test('archiving hides habit from active stream while keeping history',
        () async {
      final id = await habitRepo.createHabit(name: 'Meditate');
      final day = DateTime(2026, 12, 11);
      await completionRepo.toggleCompletion(id, day);

      await habitRepo.archiveHabit(id);

      expect(await habitRepo.watchActiveHabits().first, isEmpty);
      expect(
        (await habitRepo.watchArchivedHabits().first).map((h) => h.id),
        [id],
      );
      expect(
        await completionRepo.getCompletionsInRange(id, day, day),
        hasLength(1),
      );

      await habitRepo.restoreHabit(id);
      expect(
        (await habitRepo.watchActiveHabits().first).map((h) => h.id),
        [id],
      );
      expect(await habitRepo.watchArchivedHabits().first, isEmpty);
    });

    test('deleting habit permanently removes habit and its completions',
        () async {
      final id = await habitRepo.createHabit(name: 'Stretch');
      final day = DateTime(2026, 12, 11);
      await completionRepo.toggleCompletion(id, day);

      await habitRepo.deleteHabit(id);

      expect(await habitRepo.getHabitById(id), isNull);
      expect(
        await completionRepo.getCompletionsInRange(id, day, day),
        isEmpty,
      );
    });
  });
}
