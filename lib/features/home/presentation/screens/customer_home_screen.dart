import 'package:deliverzler/core/router/route_paths.dart';
import 'package:deliverzler/core/theme/app_spacing.dart';
import 'package:deliverzler/core/widgets/app_button.dart';
import 'package:deliverzler/core/widgets/app_card.dart';
import 'package:deliverzler/core/widgets/app_preview_banner.dart';
import 'package:deliverzler/core/widgets/app_section_header.dart';
import 'package:deliverzler/core/widgets/app_status_badge.dart';
import 'package:deliverzler/shared/preview/preview_data.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Customer home dashboard with active order, CTA, recent orders, and addresses.
class CustomerHomeScreen extends StatelessWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeOrder = PreviewData.orders.first;
    final recentOrders = PreviewData.orders.take(3).toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: theme.colorScheme.primary.withValues(
                alpha: 0.14,
              ),
              child: Text(
                'AM',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello, ${PreviewData.customerName}',
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    'Ready to ship today?',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => context.push(RoutePaths.notifications),
            icon: const Icon(Icons.notifications_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const AppPreviewBanner(),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            color: theme.colorScheme.primary.withValues(alpha: 0.06),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Send a Parcel Anywhere',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  'Book pickup, estimate pricing, and track your rider in real time.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: 'Create Delivery',
                  icon: Icons.add_box_outlined,
                  onPressed: () => context.push(RoutePaths.createDelivery),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppSectionHeader(
            title: 'Active Delivery',
            actionLabel: 'Live Track',
            onAction: () => context.go(RoutePaths.tracking),
          ),
          AppCard(
            onTap: () =>
                context.push('${RoutePaths.deliveries}/${activeOrder.id}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        activeOrder.trackingCode,
                        style: theme.textTheme.titleMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    AppStatusBadge(status: activeOrder.status),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${activeOrder.pickupAddress} to ${activeOrder.destinationAddress}',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    const Icon(Icons.schedule, size: 16),
                    const SizedBox(width: AppSpacing.xxs),
                    Expanded(
                      child: Text(
                        activeOrder.etaLabel ?? 'In progress',
                        style: theme.textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text(
                        'Rider: ${activeOrder.riderName ?? 'Assigning'}',
                        style: theme.textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppSectionHeader(
            title: 'Recent Orders',
            actionLabel: 'View All',
            onAction: () => context.go(RoutePaths.deliveries),
          ),
          ...recentOrders.map(
            (order) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                onTap: () =>
                    context.push('${RoutePaths.deliveries}/${order.id}'),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.trackingCode,
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            order.parcelSummary,
                            style: theme.textTheme.bodyMedium,
                          ),
                          Text(
                            order.createdAtLabel,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    AppStatusBadge(status: order.status),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppSectionHeader(
            title: 'Saved Addresses',
            actionLabel: 'Manage',
            onAction: () => context.push(RoutePaths.savedAddresses),
          ),
          SizedBox(
            height: 108,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: PreviewData.savedAddresses.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final addr = PreviewData.savedAddresses[index];
                return SizedBox(
                  width: 210,
                  child: AppCard(
                    onTap: () => context.push(RoutePaths.savedAddresses),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              addr.label,
                              style: theme.textTheme.titleMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          addr.street,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            onTap: () => context.push(RoutePaths.support),
            child: const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.info_outline),
              title: Text('Delivery Guidelines & Packaging Tips'),
              subtitle: Text('Ensure fragile items are labeled before pickup.'),
              trailing: Icon(Icons.chevron_right),
            ),
          ),
        ],
      ),
    );
  }
}
