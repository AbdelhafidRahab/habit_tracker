import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/global_fuctionality/data/models/app_preferences.dart';
import 'package:habit_tracker/core/global_fuctionality/data/repos/settings_repository.dart';
import 'package:habit_tracker/core/global_fuctionality/logic/app_preferences_cubit.dart';
import 'package:habit_tracker/core/reminders/reminder_scheduler.dart';
import 'package:habit_tracker/core/routing/app_router.dart';
import 'package:habit_tracker/core/routing/routes.dart';
import 'package:habit_tracker/features/habits/data/repos/completion_repository.dart';
import 'package:habit_tracker/features/habits/data/repos/habit_repository.dart';
import 'package:habit_tracker/features/habits/logic/cubit/habit_detail_cubit.dart';
import 'package:habit_tracker/features/habits/logic/cubit/habit_form_cubit.dart';
import 'package:habit_tracker/features/habits/logic/cubit/habit_list_cubit.dart';
import 'package:habit_tracker/features/insights/logic/cubit/insights_cubit.dart';
import 'package:habit_tracker/features/settings/data/backup_service.dart';
import 'package:habit_tracker/features/today/logic/cubit/today_cubit.dart';

/// Service locator — register shared dependencies once at app startup.
final GetIt getIt = GetIt.instance;

late GoRouter appRouter;

/// Registers core services, repositories, and cubits at startup.
///
/// Tests may supply an in-memory [database], a custom [reminderScheduler], and
/// an [initialLocation].
Future<void> setupDependencyInjection({
  AppDatabase? database,
  ReminderScheduler? reminderScheduler,
  String initialLocation = AppRoutes.splash,
}) async {
  // ── Database & Platform Services ──────────────────────────────────
  getIt.registerLazySingleton<AppDatabase>(
    () => database ?? AppDatabase(),
    dispose: (db) => db.close(),
  );
  getIt.registerLazySingleton<ReminderScheduler>(
    () => reminderScheduler ??
        (database != null
            ? const NoopReminderScheduler()
            : FlutterLocalNotificationsScheduler()),
  );

  // ── Repositories & Data Services ──────────────────────────────────
  getIt.registerLazySingleton<HabitRepository>(
    () => HabitRepository(
      getIt<AppDatabase>(),
      reminderScheduler: getIt<ReminderScheduler>(),
    ),
  );
  getIt.registerLazySingleton<CompletionRepository>(
    () => CompletionRepository(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<SettingsRepository>(
    () => SettingsRepository(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<BackupService>(
    () => BackupService(
      getIt<AppDatabase>(),
      reminderScheduler: getIt<ReminderScheduler>(),
    ),
  );

  // ── Cubits ────────────────────────────────────────────────────────
  getIt.registerFactory<AppPreferencesCubit>(
    () => AppPreferencesCubit(
      getIt<SettingsRepository>(),
      reminderScheduler: getIt<ReminderScheduler>(),
    ),
  );
  getIt.registerFactory<TodayCubit>(
    () => TodayCubit(
      getIt<HabitRepository>(),
      getIt<CompletionRepository>(),
    ),
  );
  getIt.registerFactory<HabitFormCubit>(
    () => HabitFormCubit(
      getIt<HabitRepository>(),
      reminderScheduler: getIt<ReminderScheduler>(),
    ),
  );
  getIt.registerFactory<HabitDetailCubit>(
    () => HabitDetailCubit(
      getIt<HabitRepository>(),
      getIt<CompletionRepository>(),
      settingsRepository: getIt<SettingsRepository>(),
    ),
  );
  getIt.registerFactory<InsightsCubit>(
    () => InsightsCubit(
      getIt<HabitRepository>(),
      getIt<CompletionRepository>(),
      settingsRepository: getIt<SettingsRepository>(),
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

/// Reconciles persisted local reminders in the background after app launch.
Future<void> syncRemindersOnStartup() async {
  try {
    final scheduler = getIt<ReminderScheduler>();
    final rawSettings = await getIt<SettingsRepository>().getAll();
    final prefs = AppPreferences.fromMap(rawSettings);
    final habits = await getIt<HabitRepository>().getAllHabits();
    if (!prefs.dailyReminderEnabled &&
        habits.every((h) => h.reminderMinutes == null)) {
      return;
    }
    await scheduler.syncAll(preferences: prefs, habits: habits);
  } catch (_) {
    // Never disrupt startup if OS notification services are unavailable.
  }
}
