import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/di/dependency_injection.dart';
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
    await tester.pump(const Duration(milliseconds: 500));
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

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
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

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
  });
}
