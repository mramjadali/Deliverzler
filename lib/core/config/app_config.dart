import 'package:deliverzler/core/config/environment.dart';

/// Centralized application configuration.
///
/// Secrets (Firebase options, Google Maps API keys) must never be hardcoded
/// here. Use `--dart-define` or platform-specific secure configuration.
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.appName,
    required this.isFirebaseConfigured,
    required this.isMapsConfigured,
  });

  factory AppConfig.fromEnvironment() {
    const envName = String.fromEnvironment(
      'APP_ENV',
      defaultValue: 'development',
    );
    const firebaseConfigured = bool.fromEnvironment('FIREBASE_CONFIGURED');
    const mapsKey = String.fromEnvironment('GOOGLE_MAPS_API_KEY');

    final environment = AppEnvironment.values.firstWhere(
      (e) => e.name == envName,
      orElse: () => AppEnvironment.development,
    );

    return AppConfig(
      environment: environment,
      appName: 'Deliverzler',
      isFirebaseConfigured: firebaseConfigured,
      isMapsConfigured: mapsKey.isNotEmpty,
    );
  }

  final AppEnvironment environment;
  final String appName;
  final bool isFirebaseConfigured;
  final bool isMapsConfigured;
}
