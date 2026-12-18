import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/di/dependency_injection.dart';
import 'package:habit_tracker/core/global_fuctionality/data/models/app_preferences.dart';
import 'package:habit_tracker/core/global_fuctionality/data/repos/settings_repository.dart';
import 'package:habit_tracker/core/routing/routes.dart';
import 'package:habit_tracker/my_app.dart';

void main() {
  late AppDatabase db;

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() async {
    await getIt.reset();
    // Create the database outside testWidgets' FakeAsync zone so Drift's
    // internal timers and close() run on the real event loop.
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

  testWidgets('app mounts on splash and transitions to Today',
      (WidgetTester tester) async {
    await setupDependencyInjection(database: db);

    await tester.pumpWidget(const MyApp());
    await tester.pump();
    expect(find.text('Habit Tracker'), findsWidgets);

    // Advance past splash duration and settle initial stream load.
    await tester.pump(const Duration(seconds: 2));
    await pumpFrames(tester);
    expect(find.text('No habits yet'), findsOneWidget);

    await unmountApp(tester);
  });

  testWidgets('creates a habit, checks it off on Today, and undoes it',
      (WidgetTester tester) async {
    await setupDependencyInjection(
      database: db,
      initialLocation: AppRoutes.today,
    );

    await tester.pumpWidget(const MyApp());
    await pumpFrames(tester);

    expect(find.text('No habits yet'), findsOneWidget);

    // Open New Habit form.
    await tester.tap(find.text('Create habit'));
    await pumpFrames(tester);
    expect(find.text('New habit'), findsOneWidget);

    // Enter name and save.
    await tester.enterText(find.byType(TextField), 'Drink water');
    await tester.tap(find.text('Create habit').last);
    await pumpFrames(tester);

    // Back on Today view with 0 of 1 completed.
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.text('0 of 1 completed'), findsOneWidget);

    // One-tap check-in.
    await tester.tap(find.text('Drink water'));
    await pumpFrames(tester);
    expect(find.text('All habits completed!'), findsOneWidget);

    // Undo same day.
    await tester.tap(find.text('Drink water'));
    await pumpFrames(tester);
    expect(find.text('0 of 1 completed'), findsOneWidget);

    await unmountApp(tester);
  });

  testWidgets('displays habit detail heatmap, streaks, and Insights tab',
      (WidgetTester tester) async {
    await setupDependencyInjection(
      database: db,
      initialLocation: AppRoutes.today,
    );

    await tester.pumpWidget(const MyApp());
    await pumpFrames(tester);

    // Create and complete a habit so streak becomes 1.
    await tester.tap(find.text('Create habit'));
    await pumpFrames(tester);
    await tester.enterText(find.byType(TextField), 'Read 20 pages');
    await tester.tap(find.text('Create habit').last);
    await pumpFrames(tester);

    await tester.tap(find.text('Read 20 pages'));
    await pumpFrames(tester);

    // Switch to Habits tab and open Habit Detail.
    await tester.tap(find.text('Habits'));
    await pumpFrames(tester);
    await tester.tap(find.text('Read 20 pages'));
    await pumpFrames(tester);

    expect(find.text('Current streak'), findsOneWidget);
    expect(find.text('Longest streak'), findsOneWidget);
    expect(find.text('Last 12 weeks'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('7 days'), 200);
    expect(find.text('7 days'), findsOneWidget);
    expect(find.text('30 days'), findsOneWidget);
    expect(find.text('90 days'), findsOneWidget);

    // Return to shell and open Insights tab.
    await tester.pageBack();
    await pumpFrames(tester);
    await tester.tap(find.text('Insights'));
    await pumpFrames(tester);

    expect(find.text('Best active streak'), findsOneWidget);
    expect(find.text('Activity · Last 12 weeks'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Habits breakdown'), 200);
    expect(find.text('Habits breakdown'), findsOneWidget);

    await unmountApp(tester);
  });

  testWidgets('updates theme mode, first weekday, and reminder on Settings tab',
      (WidgetTester tester) async {
    await setupDependencyInjection(
      database: db,
      initialLocation: AppRoutes.today,
    );

    await tester.pumpWidget(const MyApp());
    await pumpFrames(tester);

    // Navigate to the 4th bottom-bar tab: Settings.
    await tester.tap(find.text('Settings'));
    await pumpFrames(tester);

    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('First day of the week'), findsOneWidget);

    // Switch theme to Dark and verify live theme change + persistence.
    await tester.tap(find.text('Dark'));
    await pumpFrames(tester);

    final materialApp =
        tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.dark);
    expect(
      await getIt<SettingsRepository>().get(SettingKeys.themeMode),
      'dark',
    );

    // Switch first day of week to Sunday.
    await tester.tap(find.text('Sunday'));
    await pumpFrames(tester);
    expect(
      await getIt<SettingsRepository>().get(SettingKeys.firstDayOfWeek),
      '${DateTime.sunday}',
    );

    // Scroll to backup & reminder controls and verify they render.
    await tester.scrollUntilVisible(
      find.text('Export backup (JSON)'),
      200,
    );
    expect(find.text('Daily check-in reminder'), findsOneWidget);
    expect(find.text('Export backup (JSON)'), findsOneWidget);
    expect(find.text('Import backup (JSON)'), findsOneWidget);

    await unmountApp(tester);
  });
}
