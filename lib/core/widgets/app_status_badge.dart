import 'package:deliverzler/core/theme/app_colors.dart';
import 'package:deliverzler/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

enum AppStatusType {
  pending('Pending'),
  assigned('Assigned'),
  pickedUp('Picked Up'),
  inTransit('In Transit'),
  delivered('Delivered'),
  failed('Failed'),
  cancelled('Cancelled'),
  online('Online'),
  offline('Offline');

  const AppStatusType(this.label);

  final String label;
}

/// Semantic status pill badge for delivery orders and rider availability.
class AppStatusBadge extends StatelessWidget {
  const AppStatusBadge({required this.status, this.customLabel, super.key});

  final AppStatusType status;
  final String? customLabel;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = switch (status) {
      AppStatusType.pending => (
        AppColors.warning.withValues(alpha: 0.14),
        AppColors.warning,
      ),
      AppStatusType.assigned || AppStatusType.pickedUp => (
        AppColors.info.withValues(alpha: 0.14),
        AppColors.info,
      ),
      AppStatusType.inTransit => (
        AppColors.primary.withValues(alpha: 0.14),
        AppColors.primary,
      ),
      AppStatusType.delivered || AppStatusType.online => (
        AppColors.success.withValues(alpha: 0.14),
        AppColors.success,
      ),
      AppStatusType.failed || AppStatusType.cancelled => (
        AppColors.error.withValues(alpha: 0.14),
        AppColors.error,
      ),
      AppStatusType.offline => (
        Theme.of(context).colorScheme.surfaceContainerHighest,
        Theme.of(context).textTheme.bodyMedium?.color ?? Colors.grey,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      ),
      child: Text(
        customLabel ?? status.label,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: fg, fontWeight: FontWeight.w600),
      ),
    );
  }
}
