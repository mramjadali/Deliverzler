import 'package:deliverzler/core/theme/app_spacing.dart';
import 'package:deliverzler/core/widgets/app_card.dart';
import 'package:deliverzler/core/widgets/app_preview_banner.dart';
import 'package:deliverzler/core/widgets/app_snackbar.dart';
import 'package:deliverzler/shared/preview/preview_data.dart';
import 'package:flutter/material.dart';

/// Customer saved pickup/destination addresses screen.
class SavedAddressesScreen extends StatelessWidget {
  const SavedAddressesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Addresses'),
        actions: [
          IconButton(
            tooltip: 'Add Address',
            onPressed: () => AppSnackbar.show(
              context,
              message: 'Address creation & Places search connect in Phase 7.',
            ),
            icon: const Icon(Icons.add_location_alt_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const AppPreviewBanner(),
          const SizedBox(height: AppSpacing.md),
          ...PreviewData.savedAddresses.map(
            (addr) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(addr.label, style: theme.textTheme.titleMedium),
                        if (addr.isDefault) ...[
                          const SizedBox(width: AppSpacing.xs),
                          const Chip(label: Text('Default')),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      '${addr.street}, ${addr.city}',
                      style: theme.textTheme.bodyLarge,
                    ),
                    Text(
                      '${addr.contactName} • ${addr.contactPhone}',
                      style: theme.textTheme.bodyMedium,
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
