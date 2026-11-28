import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/routing/app_router.dart';

/// Service locator — register shared dependencies once at app startup.
final GetIt getIt = GetIt.instance;

late final GoRouter appRouter;

/// Registers core services, repositories, and cubits at startup.
Future<void> setupDependencyInjection() async {
  // Register local database, repositories, and cubits here.
  appRouter = createAppRouter();
}
