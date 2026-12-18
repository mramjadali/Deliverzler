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

/// Rider home dashboard with availability toggle, stats, and active assignment.
class RiderDashboardScreen extends StatefulWidget {
  const RiderDashboardScreen({super.key});

  @override
  State<RiderDashboardScreen> createState() => _RiderDashboardScreenState();
}

class _RiderDashboardScreenState extends State<RiderDashboardScreen> {
  bool _isOnline = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeAssignment = PreviewData.orders.first;
    final assignedList = PreviewData.orders
        .where(
          (o) =>
              o.status == AppStatusType.assigned ||
              o.status == AppStatusType.inTransit,
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(PreviewData.riderName, style: theme.textTheme.titleMedium),
            Text('Electric Van • EV-402', style: theme.textTheme.bodySmall),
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
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              'Availability',
                              style: theme.textTheme.titleMedium,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          AppStatusBadge(
                            status: _isOnline
                                ? AppStatusType.online
                                : AppStatusType.offline,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        _isOnline
                            ? 'Ready to receive new delivery assignments'
                            : 'Offline — you will not receive new jobs',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _isOnline,
                  onChanged: (v) => setState(() => _isOnline = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Row(
            children: [
              Expanded(
                child: _RiderStatCard(
                  label: "Today's Deliveries",
                  value: '6',
                  icon: Icons.local_shipping_outlined,
                ),
              ),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _RiderStatCard(
                  label: 'Completed',
                  value: '142',
                  icon: Icons.check_circle_outline,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AppSectionHeader(
            title: 'Active Assignment',
            actionLabel: 'Navigate',
            onAction: () => context.push(RoutePaths.riderNavigation),
          ),
          AppCard(
            onTap: () => context.push(
              '${RoutePaths.riderAssignments}/${activeAssignment.id}',
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        activeAssignment.trackingCode,
                        style: theme.textTheme.titleMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    AppStatusBadge(status: activeAssignment.status),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Pickup: ${activeAssignment.pickupAddress}',
                  style: theme.textTheme.bodyMedium,
                ),
                Text(
                  'Drop-off: ${activeAssignment.destinationAddress}',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'Open Active Delivery',
                        onPressed: () =>
                            context.push(RoutePaths.riderActiveDelivery),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppSectionHeader(
            title: 'Assigned Queue',
            actionLabel: 'View All',
            onAction: () => context.go(RoutePaths.riderAssignments),
          ),
          ...assignedList.map(
            (order) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                onTap: () =>
                    context.push('${RoutePaths.riderAssignments}/${order.id}'),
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
                          Text(
                            order.destinationAddress,
                            style: theme.textTheme.bodyMedium,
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
        ],
      ),
    );
  }
}

class _RiderStatCard extends StatelessWidget {
  const _RiderStatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(height: AppSpacing.xs),
          Text(value, style: theme.textTheme.headlineMedium),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
