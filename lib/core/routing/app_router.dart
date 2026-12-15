import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:habit_tracker/core/di/dependency_injection.dart';
import 'package:habit_tracker/core/routing/routes.dart';
import 'package:habit_tracker/features/habits/logic/cubit/habit_detail_cubit.dart';
import 'package:habit_tracker/features/habits/logic/cubit/habit_form_cubit.dart';
import 'package:habit_tracker/features/habits/logic/cubit/habit_list_cubit.dart';
import 'package:habit_tracker/features/habits/ui/archived_habits_screen.dart';
import 'package:habit_tracker/features/habits/ui/habit_detail_screen.dart';
import 'package:habit_tracker/features/habits/ui/habit_form_screen.dart';
import 'package:habit_tracker/features/habits/ui/habits_screen.dart';
import 'package:habit_tracker/features/home/ui/home_screen.dart';
import 'package:habit_tracker/features/insights/logic/cubit/insights_cubit.dart';
import 'package:habit_tracker/features/insights/ui/insights_screen.dart';
import 'package:habit_tracker/features/settings/ui/settings_screen.dart';
import 'package:habit_tracker/features/splash/ui/splash_screen.dart';
import 'package:habit_tracker/features/today/logic/cubit/today_cubit.dart';
import 'package:habit_tracker/features/today/ui/today_screen.dart';

/// Creates the app [GoRouter]. Route definitions and screen-scoped cubits live
/// here so screens stay focused on presentation.
GoRouter createAppRouter({String initialLocation = AppRoutes.splash}) {
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            HomeScreen(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.today,
                builder: (context, state) => BlocProvider<TodayCubit>(
                  create: (_) => getIt<TodayCubit>()..watchToday(),
                  child: const TodayScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.habits,
                builder: (context, state) => BlocProvider<HabitListCubit>(
                  create: (_) => getIt<HabitListCubit>(
                    param1: HabitListFilter.active,
                  )..watchHabits(),
                  child: const HabitsScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.insights,
                builder: (context, state) => BlocProvider<InsightsCubit>(
                  create: (_) => getIt<InsightsCubit>()..watchInsights(),
                  child: const InsightsScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.newHabit,
        builder: (context, state) => BlocProvider<HabitFormCubit>(
          create: (_) => getIt<HabitFormCubit>()..load(),
          child: const HabitFormScreen(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.archivedHabits,
        builder: (context, state) => BlocProvider<HabitListCubit>(
          create: (_) => getIt<HabitListCubit>(
            param1: HabitListFilter.archived,
          )..watchHabits(),
          child: const ArchivedHabitsScreen(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.editHabit,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
          return BlocProvider<HabitFormCubit>(
            create: (_) => getIt<HabitFormCubit>()..load(habitId: id),
            child: const HabitFormScreen(),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.habitDetail,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
          return BlocProvider<HabitDetailCubit>(
            create: (_) => getIt<HabitDetailCubit>()..watchHabit(id),
            child: const HabitDetailScreen(),
          );
        },
      ),
    ],
  );
}
