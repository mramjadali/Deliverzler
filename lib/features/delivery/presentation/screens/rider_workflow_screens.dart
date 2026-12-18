import 'package:deliverzler/core/router/route_paths.dart';
import 'package:deliverzler/core/theme/app_spacing.dart';
import 'package:deliverzler/core/widgets/app_button.dart';
import 'package:deliverzler/core/widgets/app_card.dart';
import 'package:deliverzler/core/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Rider pickup confirmation screen.
class PickupConfirmationScreen extends StatefulWidget {
  const PickupConfirmationScreen({super.key});

  @override
  State<PickupConfirmationScreen> createState() =>
      _PickupConfirmationScreenState();
}

class _PickupConfirmationScreenState extends State<PickupConfirmationScreen> {
  bool _parcelVerified = false;
  bool _labelScanned = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Pickup Confirmation')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Verify Parcel Before Departure',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _parcelVerified,
                  onChanged: (v) =>
                      setState(() => _parcelVerified = v ?? false),
                  title: const Text('Parcel condition & packaging checked'),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _labelScanned,
                  onChanged: (v) => setState(() => _labelScanned = v ?? false),
                  title: const Text('Tracking label matched (DLV-2026-1042)'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Confirm Pickup & Start Transit',
            onPressed: (_parcelVerified && _labelScanned)
                ? () {
                    AppSnackbar.show(
                      context,
                      message:
                          'Pickup status updates connect to Firestore in Phase 6.',
                    );
                    context.push(RoutePaths.riderActiveDelivery);
                  }
                : null,
          ),
        ],
      ),
    );
  }
}

/// Active delivery execution & navigation entry screen.
class ActiveDeliveryScreen extends StatelessWidget {
  const ActiveDeliveryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Active Delivery')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DLV-2026-1042 • En Route',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.xs),
                const Text('Destination: 880 Harrison St, Apt 12B'),
                const Text('Recipient: Alex Morgan'),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: 'Open Turn-by-Turn Navigation',
                  icon: Icons.directions,
                  onPressed: () => context.push(RoutePaths.riderNavigation),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Complete Delivery & Capture Proof',
            icon: Icons.check_circle_outline,
            onPressed: () => context.push(RoutePaths.riderProofOfDelivery),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Report Failed Delivery',
            variant: AppButtonVariant.outlined,
            icon: Icons.error_outline,
            onPressed: () => context.push(RoutePaths.riderFailedDelivery),
          ),
        ],
      ),
    );
  }
}

/// Rider navigation screen (Google Maps Directions/Routes connect in Phase 7).
class RiderNavigationScreen extends StatelessWidget {
  const RiderNavigationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Route Navigation')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  border: Border.all(color: theme.colorScheme.outline),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.navigation,
                      size: 56,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Google Maps Navigation (Phase 7)',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    const Text(
                      'Routes API & live Geolocator updates connect in Phase 7.',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'Arrived at Destination',
              onPressed: () => context.push(RoutePaths.riderProofOfDelivery),
            ),
          ],
        ),
      ),
    );
  }
}

/// Proof of delivery & delivery completion screen.
class ProofOfDeliveryScreen extends StatefulWidget {
  const ProofOfDeliveryScreen({super.key});

  @override
  State<ProofOfDeliveryScreen> createState() => _ProofOfDeliveryScreenState();
}

class _ProofOfDeliveryScreenState extends State<ProofOfDeliveryScreen> {
  final _recipientController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _recipientController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Proof of Delivery')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Capture Delivery Confirmation',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton.icon(
                  onPressed: () => AppSnackbar.show(
                    context,
                    message:
                        'Camera & Firebase Storage upload connect in Phase 6.',
                  ),
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Attach Delivery Photo'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _recipientController,
                  decoration: const InputDecoration(
                    labelText: 'Received By (Name)',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'Delivery Notes (Optional)',
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: 'Complete Delivery',
                  onPressed: () {
                    AppSnackbar.show(
                      context,
                      message:
                          'Delivery completion connects to Firestore in Phase 6.',
                    );
                    context.go(RoutePaths.riderDashboard);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Failed delivery reporting screen.
class FailedDeliveryScreen extends StatefulWidget {
  const FailedDeliveryScreen({super.key});

  @override
  State<FailedDeliveryScreen> createState() => _FailedDeliveryScreenState();
}

class _FailedDeliveryScreenState extends State<FailedDeliveryScreen> {
  String _reason = 'Recipient unavailable';
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Report Failed Delivery')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select Failure Reason',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  initialValue: _reason,
                  decoration: const InputDecoration(labelText: 'Reason'),
                  items: const [
                    DropdownMenuItem(
                      value: 'Recipient unavailable',
                      child: Text('Recipient unavailable'),
                    ),
                    DropdownMenuItem(
                      value: 'Incorrect address',
                      child: Text('Incorrect address'),
                    ),
                    DropdownMenuItem(
                      value: 'Access restricted',
                      child: Text('Access restricted'),
                    ),
                    DropdownMenuItem(
                      value: 'Package damaged',
                      child: Text('Package damaged'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _reason = v);
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'Additional Details',
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: 'Submit Failure Report',
                  onPressed: () {
                    AppSnackbar.show(
                      context,
                      message:
                          'Failure reporting connects to Firestore in Phase 6.',
                    );
                    context.go(RoutePaths.riderDashboard);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
