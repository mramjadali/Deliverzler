import 'package:deliverzler/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

enum AppSnackbarType { info, success, warning, error }

/// Centralized snackbar helper with semantic colors.
abstract final class AppSnackbar {
  static void show(
    BuildContext context, {
    required String message,
    AppSnackbarType type = AppSnackbarType.info,
  }) {
    final Color background = switch (type) {
      AppSnackbarType.info => AppColors.secondary,
      AppSnackbarType.success => AppColors.success,
      AppSnackbarType.warning => AppColors.warning,
      AppSnackbarType.error => AppColors.error,
    };

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, style: const TextStyle(color: Colors.white)),
          backgroundColor: background,
        ),
      );
  }
}
