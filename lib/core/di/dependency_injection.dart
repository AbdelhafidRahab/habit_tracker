import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/global_fuctionality/data/repos/settings_repository.dart';
import 'package:habit_tracker/core/routing/app_router.dart';
import 'package:habit_tracker/features/habits/data/repos/completion_repository.dart';
import 'package:habit_tracker/features/habits/data/repos/habit_repository.dart';

/// Service locator — register shared dependencies once at app startup.
final GetIt getIt = GetIt.instance;

late final GoRouter appRouter;

/// Registers core services, repositories, and cubits at startup.
Future<void> setupDependencyInjection() async {
  // ── Database ──────────────────────────────────────────────────────
  getIt.registerLazySingleton<AppDatabase>(() => AppDatabase());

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

  // ── Routing ───────────────────────────────────────────────────────
  appRouter = createAppRouter();
}
