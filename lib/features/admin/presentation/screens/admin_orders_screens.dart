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

/// Admin orders management list.
class AdminOrdersScreen extends StatelessWidget {
  const AdminOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Orders Management')),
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
                    context.push('${RoutePaths.adminOrders}/${order.id}'),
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
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      'Customer: ${order.customerName}',
                      style: theme.textTheme.bodyMedium,
                    ),
                    Text(
                      'Rider: ${order.riderName ?? 'Unassigned'}',
                      style: theme.textTheme.bodySmall,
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

/// Admin order details with rider assignment navigation.
class AdminOrderDetailsScreen extends StatelessWidget {
  const AdminOrderDetailsScreen({required this.orderId, super.key});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final order = PreviewData.orders.firstWhere(
      (o) => o.id == orderId,
      orElse: () => PreviewData.orders.first,
    );

    return Scaffold(
      appBar: AppBar(title: Text('Order ${order.trackingCode}')),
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
                Text('Pickup: ${order.pickupAddress}'),
                Text('Destination: ${order.destinationAddress}'),
                Text('Parcel: ${order.parcelSummary} (${order.weightKg} kg)'),
                Text('Assigned Rider: ${order.riderName ?? 'None'}'),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Assign / Reassign Rider',
            icon: Icons.assignment_ind_outlined,
            onPressed: () =>
                context.push('${RoutePaths.adminAssignRider}/${order.id}'),
          ),
        ],
      ),
    );
  }
}

/// Admin rider assignment screen.
class DeliveryAssignmentScreen extends StatelessWidget {
  const DeliveryAssignmentScreen({required this.orderId, super.key});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Assign Delivery Rider')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const AppPreviewBanner(),
          const SizedBox(height: AppSpacing.md),
          ...PreviewData.riders
              .where((r) => r.isApproved)
              .map(
                (rider) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: AppCard(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                rider.name,
                                style: theme.textTheme.titleMedium,
                              ),
                              Text(
                                '${rider.vehicle} • ${rider.zone}',
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 110,
                          child: AppButton(
                            label: 'Assign',
                            onPressed: () {
                              AppSnackbar.show(
                                context,
                                message:
                                    'Rider assignment connects to Firestore & FCM in Phase 6.',
                              );
                              context.pop();
                            },
                          ),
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
