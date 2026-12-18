import 'package:deliverzler/core/router/route_paths.dart';
import 'package:deliverzler/core/theme/app_spacing.dart';
import 'package:deliverzler/core/widgets/app_card.dart';
import 'package:deliverzler/core/widgets/app_preview_banner.dart';
import 'package:deliverzler/core/widgets/app_status_badge.dart';
import 'package:deliverzler/shared/preview/preview_data.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Rider assigned deliveries list.
class RiderAssignmentsScreen extends StatelessWidget {
  const RiderAssignmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Assigned Deliveries')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const AppPreviewBanner(),
          const SizedBox(height: AppSpacing.md),
          ...PreviewData.orders.map(
            (order) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                onTap: () =>
                    context.push('${RoutePaths.riderAssignments}/${order.id}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          order.trackingCode,
                          style: theme.textTheme.titleMedium,
                        ),
                        AppStatusBadge(status: order.status),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Pickup: ${order.pickupAddress}',
                      style: theme.textTheme.bodyMedium,
                    ),
                    Text(
                      'Drop-off: ${order.destinationAddress}',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(order.parcelSummary, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
