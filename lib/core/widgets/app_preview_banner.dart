import 'package:deliverzler/core/theme/app_colors.dart';
import 'package:deliverzler/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// Subtle banner indicating Phase 3 UI preview data (not live backend data).
class AppPreviewBanner extends StatelessWidget {
  const AppPreviewBanner({
    this.message =
        'Development Preview Data — Connect Firebase & Maps in Phases 4–7 for live data.',
    super.key,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.info.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.science_outlined, size: 18, color: AppColors.info),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.info,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
