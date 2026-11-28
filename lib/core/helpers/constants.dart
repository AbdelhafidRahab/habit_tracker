/// App-wide constants.
abstract final class AppConstants {
  static const String appName = 'Habit Tracker';
  static const String appVersion = '0.1.0';

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  /// Minimum time splash stays visible (branding).
  static const Duration splashDuration = Duration(milliseconds: 1800);

  /// Page / sheet transitions.
  static const Duration pageTransitionDuration = Duration(milliseconds: 300);
}
