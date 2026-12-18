import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Provides [SharedPreferences] initialized during app startup.
///
/// May be `null` in isolated widget tests unless overridden.
final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) {
  return null;
});
