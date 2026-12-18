import 'package:deliverzler/core/router/route_paths.dart';
import 'package:deliverzler/core/theme/app_spacing.dart';
import 'package:deliverzler/core/widgets/app_button.dart';
import 'package:deliverzler/core/widgets/app_card.dart';
import 'package:deliverzler/core/widgets/app_preview_banner.dart';
import 'package:deliverzler/core/widgets/app_snackbar.dart';
import 'package:deliverzler/core/widgets/app_status_badge.dart';
import 'package:deliverzler/shared/preview/preview_data.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Admin rider management & approval entry screen.
class RiderManagementScreen extends StatelessWidget {
  const RiderManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rider Management'),
        actions: [
          TextButton(
            onPressed: () => context.push(RoutePaths.adminRiderApproval),
            child: const Text('Approvals'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const AppPreviewBanner(),
          const SizedBox(height: AppSpacing.md),
          ...PreviewData.riders.map(
            (rider) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(rider.name, style: theme.textTheme.titleMedium),
                          Text(
                            '${rider.vehicle} • ${rider.zone}',
                            style: theme.textTheme.bodyMedium,
                          ),
                          Text(
                            rider.isApproved ? 'Approved' : 'Pending Approval',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    AppStatusBadge(
                      status: rider.isOnline
                          ? AppStatusType.online
                          : AppStatusType.offline,
                    ),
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

/// Admin pending rider approval screen.
class RiderApprovalScreen extends StatelessWidget {
  const RiderApprovalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pendingRiders = PreviewData.riders
        .where((r) => !r.isApproved)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Rider Approvals')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const AppPreviewBanner(),
          const SizedBox(height: AppSpacing.md),
          ...pendingRiders.map(
            (rider) => AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(rider.name, style: theme.textTheme.titleLarge),
                  Text('${rider.vehicle} • Zone: ${rider.zone}'),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: 'Reject',
                          variant: AppButtonVariant.outlined,
                          onPressed: () => AppSnackbar.show(
                            context,
                            message: 'Approval workflow connects in Phase 6.',
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: AppButton(
                          label: 'Approve Rider',
                          onPressed: () => AppSnackbar.show(
                            context,
                            message: 'Approval workflow connects in Phase 6.',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Admin customer management screen.
class CustomerManagementScreen extends StatelessWidget {
  const CustomerManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Customer Management')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const AppPreviewBanner(),
          const SizedBox(height: AppSpacing.md),
          ...PreviewData.customers.map(
            (customer) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            customer.name,
                            style: theme.textTheme.titleMedium,
                          ),
                          Text(
                            customer.email,
                            style: theme.textTheme.bodyMedium,
                          ),
                          Text(
                            'Joined ${customer.joinedLabel}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Chip(label: Text('${customer.orderCount} orders')),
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
