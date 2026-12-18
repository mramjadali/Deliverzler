import 'package:deliverzler/core/config/app_config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the immutable [AppConfig] for the current build environment.
final appConfigProvider = Provider<AppConfig>((ref) {
  return AppConfig.fromEnvironment();
});
