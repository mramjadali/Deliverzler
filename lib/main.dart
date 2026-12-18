import 'package:deliverzler/app/app.dart';
import 'package:deliverzler/app/app_initializer.dart';
import 'package:deliverzler/shared/providers/app_config_provider.dart';
import 'package:deliverzler/shared/providers/shared_preferences_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  final bootstrap = await AppInitializer.initialize();

  runApp(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(bootstrap.config),
        sharedPreferencesProvider.overrideWithValue(
          bootstrap.sharedPreferences,
        ),
      ],
      child: const DeliverzlerApp(),
    ),
  );
}
