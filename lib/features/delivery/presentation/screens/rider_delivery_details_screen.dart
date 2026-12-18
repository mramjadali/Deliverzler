import 'package:deliverzler/core/router/route_paths.dart';
import 'package:deliverzler/core/theme/app_spacing.dart';
import 'package:deliverzler/core/widgets/app_button.dart';
import 'package:deliverzler/core/widgets/app_card.dart';
import 'package:deliverzler/core/widgets/app_status_badge.dart';
import 'package:deliverzler/shared/preview/preview_data.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Rider delivery details with accessible workflow actions.
class RiderDeliveryDetailsScreen extends StatelessWidget {
  const RiderDeliveryDetailsScreen({required this.orderId, super.key});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final order = PreviewData.orders.firstWhere(
      (o) => o.id == orderId,
      orElse: () => PreviewData.orders.first,
    );

    return Scaffold(
      appBar: AppBar(title: Text(order.trackingCode)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(order.customerName, style: theme.textTheme.titleLarge),
                    AppStatusBadge(status: order.status),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text('Parcel: ${order.parcelSummary} (${order.weightKg} kg)'),
                const Divider(height: AppSpacing.lg),
                Text('Pickup', style: theme.textTheme.labelLarge),
                Text(order.pickupAddress, style: theme.textTheme.bodyMedium),
                const SizedBox(height: AppSpacing.sm),
                Text('Destination', style: theme.textTheme.labelLarge),
                Text(
                  order.destinationAddress,
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Confirm Pickup',
            icon: Icons.qr_code_scanner,
            onPressed: () => context.push(RoutePaths.riderPickupConfirmation),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Active Delivery & Navigation',
            variant: AppButtonVariant.secondary,
            icon: Icons.navigation_outlined,
            onPressed: () => context.push(RoutePaths.riderActiveDelivery),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Capture Proof of Delivery',
            variant: AppButtonVariant.outlined,
            icon: Icons.verified_outlined,
            onPressed: () => context.push(RoutePaths.riderProofOfDelivery),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Report Failed Delivery',
            variant: AppButtonVariant.outlined,
            icon: Icons.report_problem_outlined,
            onPressed: () => context.push(RoutePaths.riderFailedDelivery),
          ),
        ],
      ),
    );
  }
}
