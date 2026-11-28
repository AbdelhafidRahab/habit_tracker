import 'package:flutter/material.dart';
import 'package:habit_tracker/core/di/dependency_injection.dart';
import 'package:habit_tracker/core/theming/styles.dart';

/// Root widget — wires theme and routing.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Habit Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: appRouter,
    );
  }
}
