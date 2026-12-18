import 'package:deliverzler/core/router/route_paths.dart';
import 'package:deliverzler/core/theme/app_spacing.dart';
import 'package:deliverzler/core/widgets/app_button.dart';
import 'package:deliverzler/core/widgets/app_card.dart';
import 'package:deliverzler/core/widgets/app_preview_banner.dart';
import 'package:deliverzler/core/widgets/app_snackbar.dart';
import 'package:deliverzler/core/widgets/app_text_field.dart';
import 'package:deliverzler/shared/preview/preview_data.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Admin delivery pricing configuration screen.
class PricingConfigScreen extends StatefulWidget {
  const PricingConfigScreen({super.key});

  @override
  State<PricingConfigScreen> createState() => _PricingConfigScreenState();
}

class _PricingConfigScreenState extends State<PricingConfigScreen> {
  final _baseFeeController = TextEditingController(text: '11.00');
  final _perKmController = TextEditingController(text: '1.50');
  final _perKgController = TextEditingController(text: '1.25');

  @override
  void dispose() {
    _baseFeeController.dispose();
    _perKmController.dispose();
    _perKgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pricing Configuration')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const AppPreviewBanner(),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              children: [
                AppTextField(
                  label: 'Base Pickup Fee (\$)',
                  controller: _baseFeeController,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Rate per Kilometer (\$)',
                  controller: _perKmController,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Rate per Kilogram (\$)',
                  controller: _perKgController,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: 'Save Pricing Rules',
                  onPressed: () => AppSnackbar.show(
                    context,
                    message: 'Pricing rules sync to Firestore in Phase 6.',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Admin payment monitoring screen.
class PaymentMonitoringScreen extends StatelessWidget {
  const PaymentMonitoringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Payment Monitoring')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const AppPreviewBanner(),
          const SizedBox(height: AppSpacing.md),
          ...PreviewData.payments.map(
            (pay) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pay.orderCode,
                            style: theme.textTheme.titleMedium,
                          ),
                          Text(
                            '${pay.method} • ${pay.dateLabel}',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '\$${pay.amount.toStringAsFixed(2)}',
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(pay.statusLabel, style: theme.textTheme.bodySmall),
                      ],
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

/// Admin reports & analytics screen.
class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Reports & Analytics')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const AppPreviewBanner(),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Operations Summary', style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.sm),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('On-Time Delivery Rate'),
                  trailing: Text('96.4%'),
                ),
                const Divider(),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Average Delivery Duration'),
                  trailing: Text('34 mins'),
                ),
                const Divider(),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Weekly Gross Volume'),
                  trailing: Text('\$5,480.00'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Admin settings & operations hub screen.
class AdminSettingsScreen extends StatelessWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Settings')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AppCard(
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.people_outline),
                  title: const Text('Customer Management'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(RoutePaths.adminCustomers),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.attach_money),
                  title: const Text('Delivery Pricing Configuration'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(RoutePaths.adminPricing),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.payments_outlined),
                  title: const Text('Payment Monitoring'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(RoutePaths.adminPayments),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.bar_chart_outlined),
                  title: const Text('Reports & Analytics'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(RoutePaths.adminReports),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.settings_outlined),
                  title: const Text('App Theme & Role Switcher'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(RoutePaths.settings),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.logout, color: theme.colorScheme.error),
                  title: Text(
                    'Sign Out',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                  onTap: () => context.go(RoutePaths.login),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
