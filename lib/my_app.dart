import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:habit_tracker/core/di/dependency_injection.dart';
import 'package:habit_tracker/core/global_fuctionality/data/models/app_preferences.dart';
import 'package:habit_tracker/core/global_fuctionality/logic/app_preferences_cubit.dart';
import 'package:habit_tracker/core/theming/styles.dart';

/// Root widget — wires reactive user preferences, light/dark themes, and
/// routing.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AppPreferencesCubit>(
      create: (_) => getIt<AppPreferencesCubit>()..watchPreferences(),
      child: BlocBuilder<AppPreferencesCubit, AppPreferences>(
        builder: (context, prefs) {
          return MaterialApp.router(
            title: 'Habit Tracker',
            debugShowCheckedModeBanner: false,
            themeMode: prefs.themeMode,
            theme: AppTheme.light(accentArgb: prefs.accentColor),
            darkTheme: AppTheme.dark(accentArgb: prefs.accentColor),
            routerConfig: appRouter,
          );
        },
      ),
    );
  }
}
