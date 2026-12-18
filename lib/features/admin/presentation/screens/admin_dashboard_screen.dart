import 'package:deliverzler/core/router/route_paths.dart';
import 'package:deliverzler/core/theme/app_colors.dart';
import 'package:deliverzler/core/theme/app_spacing.dart';
import 'package:deliverzler/core/widgets/app_card.dart';
import 'package:deliverzler/core/widgets/app_preview_banner.dart';
import 'package:deliverzler/core/widgets/app_section_header.dart';
import 'package:deliverzler/core/widgets/app_status_badge.dart';
import 'package:deliverzler/shared/preview/preview_data.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Admin operations dashboard with KPIs, weekly analytics chart, and rider metrics.
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const kpis = [
      (
        'Total Deliveries',
        '342',
        Icons.local_shipping_outlined,
        AppColors.primary,
      ),
      (
        'Pending Orders',
        '18',
        Icons.pending_actions_outlined,
        AppColors.warning,
      ),
      ('Active Orders', '27', Icons.sync_outlined, AppColors.info),
      ('Completed', '297', Icons.check_circle_outline, AppColors.success),
      ('Customers', '128', Icons.people_outline, AppColors.primary),
      ('Riders', '24', Icons.two_wheeler_outlined, AppColors.secondary),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Reports & Analytics',
            onPressed: () => context.push(RoutePaths.adminReports),
            icon: const Icon(Icons.bar_chart_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const AppPreviewBanner(
            message:
                'Admin Preview Data — Live Firestore metrics & Cloud Functions connect in Phase 6.',
          ),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 900
                  ? 3
                  : constraints.maxWidth >= 520
                  ? 2
                  : 2;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: kpis.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: AppSpacing.sm,
                  mainAxisSpacing: AppSpacing.sm,
                  childAspectRatio: 1.55,
                ),
                itemBuilder: (context, index) {
                  final (label, value, icon, color) = kpis[index];
                  return AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icon, color: color, size: 22),
                        const SizedBox(height: AppSpacing.xs),
                        Text(value, style: theme.textTheme.headlineMedium),
                        Text(
                          label,
                          style: theme.textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          AppSectionHeader(
            title: 'Weekly Delivery Analytics',
            actionLabel: 'Full Report',
            onAction: () => context.push(RoutePaths.adminReports),
          ),
          AppCard(
            child: SizedBox(
              height: 160,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: PreviewData.weeklyVolume.map((point) {
                  final heightFactor = (point.deliveries / 80).clamp(0.1, 1.0);
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '${point.deliveries}',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 4),
                          Flexible(
                            child: FractionallySizedBox(
                              heightFactor: heightFactor,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(point.label, style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppSectionHeader(
            title: 'Recent Orders',
            actionLabel: 'Manage',
            onAction: () => context.go(RoutePaths.adminOrders),
          ),
          ...PreviewData.orders
              .take(3)
              .map(
                (order) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: AppCard(
                    onTap: () =>
                        context.push('${RoutePaths.adminOrders}/${order.id}'),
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
                                '${order.customerName} • ${order.parcelSummary}',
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
          const SizedBox(height: AppSpacing.md),
          AppSectionHeader(
            title: 'Rider Performance',
            actionLabel: 'All Riders',
            onAction: () => context.go(RoutePaths.adminRiders),
          ),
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
                                '${rider.zone} • ${rider.completedCount} completed',
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        Chip(label: Text('${rider.rating} ★')),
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
