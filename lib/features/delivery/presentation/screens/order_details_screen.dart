import 'package:deliverzler/core/router/route_paths.dart';
import 'package:deliverzler/core/theme/app_spacing.dart';
import 'package:deliverzler/core/widgets/app_button.dart';
import 'package:deliverzler/core/widgets/app_card.dart';
import 'package:deliverzler/core/widgets/app_status_badge.dart';
import 'package:deliverzler/shared/preview/preview_data.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Detailed view of a single customer delivery order.
class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({required this.orderId, super.key});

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
                    Text('Order Status', style: theme.textTheme.titleMedium),
                    AppStatusBadge(status: order.status),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Parcel: ${order.parcelSummary}',
                  style: theme.textTheme.bodyLarge,
                ),
                Text(
                  'Weight: ${order.weightKg} kg',
                  style: theme.textTheme.bodyMedium,
                ),
                Text(
                  'Service: ${order.deliveryOption}',
                  style: theme.textTheme.bodyMedium,
                ),
                const Divider(height: AppSpacing.lg),
                Text('Pickup Address', style: theme.textTheme.labelLarge),
                Text(order.pickupAddress, style: theme.textTheme.bodyMedium),
                const SizedBox(height: AppSpacing.sm),
                Text('Destination Address', style: theme.textTheme.labelLarge),
                Text(
                  order.destinationAddress,
                  style: theme.textTheme.bodyMedium,
                ),
                const Divider(height: AppSpacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Estimated Total', style: theme.textTheme.titleMedium),
                    Text(
                      '\$${order.estimatedPrice.toStringAsFixed(2)}',
                      style: theme.textTheme.headlineMedium,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Track Live Delivery',
            icon: Icons.gps_fixed,
            onPressed: () => context.go(RoutePaths.tracking),
          ),
        ],
      ),
    );
  }
}
