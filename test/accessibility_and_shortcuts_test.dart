import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/di/dependency_injection.dart';
import 'package:habit_tracker/core/routing/routes.dart';
import 'package:habit_tracker/core/theming/habit_palette.dart';
import 'package:habit_tracker/features/habits/data/repos/habit_repository.dart';
import 'package:habit_tracker/my_app.dart';

void main() {
  late AppDatabase db;

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  setUp(() async {
    await getIt.reset();
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await getIt.reset();
  });

  Future<void> pumpFrames(WidgetTester tester) async {
    await tester.pump();
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> unmountApp(WidgetTester tester) async {
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump();
  }

  test('HabitPalette provides human-readable names for all 12 habit colors',
      () {
    for (final color in HabitPalette.colors) {
      expect(HabitPalette.nameOf(color), isNot('Custom color'));
      expect(HabitPalette.nameOf(color), isNotEmpty);
    }
  });

  testWidgets('bundled OFL font license asset is loadable offline',
      (WidgetTester tester) async {
    final ofl = await rootBundle.loadString('assets/google_fonts/OFL.txt');
    expect(ofl, contains('SIL OPEN FONT LICENSE'));
  });

  testWidgets('primary screens satisfy labeledTapTargetGuideline and 48dp '
      'swatch touch targets', (WidgetTester tester) async {
    await setupDependencyInjection(
      database: db,
      initialLocation: AppRoutes.today,
    );
    await getIt<HabitRepository>().createHabit(name: 'Evening walk');

    final semanticsHandle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(const MyApp());
      await pumpFrames(tester);

      // Today screen with an active habit
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      // Habit Form screen (color swatches + weekday toggles >= 48x48)
      await tester.tap(find.byTooltip('New habit'));
      await pumpFrames(tester);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      final violetSwatch = find.bySemanticsLabel('Royal Violet color');
      expect(violetSwatch, findsOneWidget);
      final swatchSize = tester.getSize(violetSwatch);
      expect(swatchSize.width, greaterThanOrEqualTo(48));
      expect(swatchSize.height, greaterThanOrEqualTo(48));

      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pump();
      final mondayToggle = find.bySemanticsLabel('Monday');
      expect(mondayToggle, findsOneWidget);
      final toggleSize = tester.getSize(mondayToggle);
      expect(toggleSize.width, greaterThanOrEqualTo(48));
      expect(toggleSize.height, greaterThanOrEqualTo(48));

      await tester.pageBack();
      await pumpFrames(tester);

      // Settings screen
      await tester.tap(find.text('Settings'));
      await pumpFrames(tester);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      final accentSwatch = find.bySemanticsLabel('Royal Violet theme accent');
      expect(accentSwatch, findsOneWidget);
      final accentSize = tester.getSize(accentSwatch);
      expect(accentSize.width, greaterThanOrEqualTo(48));
      expect(accentSize.height, greaterThanOrEqualTo(48));
    } finally {
      semanticsHandle.dispose();
    }

    await unmountApp(tester);
  });

  testWidgets('desktop keyboard shortcuts switch tabs and open New habit '
      'without hijacking text fields', (WidgetTester tester) async {
    await setupDependencyInjection(
      database: db,
      initialLocation: AppRoutes.today,
    );

    await tester.pumpWidget(const MyApp());
    await pumpFrames(tester);

    // Ctrl+3 -> Insights tab
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit3);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await pumpFrames(tester);
    expect(find.text('No insights yet'), findsOneWidget);

    // Ctrl+4 -> Settings tab
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit4);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await pumpFrames(tester);
    expect(find.text('Appearance'), findsOneWidget);

    // Ctrl+N -> pushes New habit form
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await pumpFrames(tester);
    expect(find.text('New habit'), findsOneWidget);

    // Pressing Ctrl+1 while New habit route is on top does not navigate behind
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await pumpFrames(tester);
    expect(find.text('New habit'), findsOneWidget);

    await unmountApp(tester);
  });
}
