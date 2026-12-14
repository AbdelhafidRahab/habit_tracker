import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/global_fuctionality/data/repos/settings_repository.dart';
import 'package:habit_tracker/core/routing/app_router.dart';
import 'package:habit_tracker/core/routing/routes.dart';
import 'package:habit_tracker/features/habits/data/repos/completion_repository.dart';
import 'package:habit_tracker/features/habits/data/repos/habit_repository.dart';
import 'package:habit_tracker/features/habits/logic/cubit/habit_detail_cubit.dart';
import 'package:habit_tracker/features/habits/logic/cubit/habit_form_cubit.dart';
import 'package:habit_tracker/features/habits/logic/cubit/habit_list_cubit.dart';
import 'package:habit_tracker/features/insights/logic/cubit/insights_cubit.dart';
import 'package:habit_tracker/features/today/logic/cubit/today_cubit.dart';

/// Service locator — register shared dependencies once at app startup.
final GetIt getIt = GetIt.instance;

late GoRouter appRouter;

/// Registers core services, repositories, and cubits at startup.
///
/// Tests may supply an in-memory [database] and a custom [initialLocation].
Future<void> setupDependencyInjection({
  AppDatabase? database,
  String initialLocation = AppRoutes.splash,
}) async {
  // ── Database ──────────────────────────────────────────────────────
  getIt.registerLazySingleton<AppDatabase>(
    () => database ?? AppDatabase(),
    dispose: (db) => db.close(),
  );

  // ── Repositories ──────────────────────────────────────────────────
  getIt.registerLazySingleton<HabitRepository>(
    () => HabitRepository(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<CompletionRepository>(
    () => CompletionRepository(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<SettingsRepository>(
    () => SettingsRepository(getIt<AppDatabase>()),
  );

  // ── Cubits ────────────────────────────────────────────────────────
  getIt.registerFactory<TodayCubit>(
    () => TodayCubit(
      getIt<HabitRepository>(),
      getIt<CompletionRepository>(),
    ),
  );
  getIt.registerFactory<HabitFormCubit>(
    () => HabitFormCubit(getIt<HabitRepository>()),
  );
  getIt.registerFactory<HabitDetailCubit>(
    () => HabitDetailCubit(
      getIt<HabitRepository>(),
      getIt<CompletionRepository>(),
    ),
  );
  getIt.registerFactory<InsightsCubit>(
    () => InsightsCubit(
      getIt<HabitRepository>(),
      getIt<CompletionRepository>(),
    ),
  );
  getIt.registerFactoryParam<HabitListCubit, HabitListFilter, void>(
    (filter, _) => HabitListCubit(
      getIt<HabitRepository>(),
      filter: filter,
      completionRepository: getIt<CompletionRepository>(),
    ),
  );

  // ── Routing ───────────────────────────────────────────────────────
  appRouter = createAppRouter(initialLocation: initialLocation);
}
