import 'package:deliverzler/core/config/app_config.dart';
import 'package:deliverzler/core/logger/app_logger.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Holds initialized startup dependencies injected into [ProviderScope].
class AppBootstrap {
  const AppBootstrap({required this.config, required this.sharedPreferences});

  final AppConfig config;
  final SharedPreferences sharedPreferences;
}

/// Performs safe, ordered startup initialization before `runApp`.
abstract final class AppInitializer {
  static Future<AppBootstrap> initialize() async {
    WidgetsFlutterBinding.ensureInitialized();

    final config = AppConfig.fromEnvironment();
    final sharedPreferences = await SharedPreferences.getInstance();

    if (!config.isFirebaseConfigured) {
      AppLogger.warning(
        'Firebase is not configured yet. Running in Phase 2 foundation mode. '
        'Follow FIREBASE_SETUP.md to configure Firebase.',
      );
    }

    if (!config.isMapsConfigured) {
      AppLogger.warning(
        'Google Maps API key is not configured. Follow GOOGLE_MAPS_SETUP.md.',
      );
    }

    return AppBootstrap(config: config, sharedPreferences: sharedPreferences);
  }
}
