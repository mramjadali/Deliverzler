/// Application-wide non-UI constants.
abstract final class AppConstants {
  static const String appName = 'Deliverzler';
  static const String applicationId = 'com.deliverzler.app';

  // SharedPreferences keys
  static const String themeModeKey = 'deliverzler_theme_mode';

  // Pagination & limits
  static const int defaultPageSize = 20;
  static const int maxUploadSizeBytes = 5 * 1024 * 1024; // 5 MB
}
