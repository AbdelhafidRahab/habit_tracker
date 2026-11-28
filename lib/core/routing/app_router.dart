import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/routing/routes.dart';
import 'package:habit_tracker/features/home/ui/home_screen.dart';
import 'package:habit_tracker/features/splash/ui/splash_screen.dart';

/// Creates the app [GoRouter]. Keep route tables here — screens stay dumb.
GoRouter createAppRouter() {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
    ],
  );
}
