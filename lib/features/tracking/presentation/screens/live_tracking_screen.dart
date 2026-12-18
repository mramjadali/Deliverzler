import 'package:deliverzler/core/theme/app_colors.dart';
import 'package:deliverzler/core/theme/app_spacing.dart';
import 'package:deliverzler/core/widgets/app_card.dart';
import 'package:deliverzler/core/widgets/app_preview_banner.dart';
import 'package:deliverzler/core/widgets/app_status_badge.dart';
import 'package:deliverzler/features/tracking/presentation/providers/tracking_providers.dart';
import 'package:deliverzler/shared/preview/preview_data.dart';
import 'package:deliverzler/shared/providers/app_config_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Customer live tracking screen.
///
/// Renders [GoogleMap] with real rider location updates when both Google Maps
/// and Firebase are configured; otherwise displays a configuration notice
/// without simulating GPS coordinates.
class LiveTrackingScreen extends ConsumerWidget {
  const LiveTrackingScreen({this.deliveryId, super.key});

  final String? deliveryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final config = ref.watch(appConfigProvider);
    final activeOrder = PreviewData.orders.first;
    final trackedId = deliveryId ?? activeOrder.id;
    final riderLocationAsync = ref.watch(deliveryLocationProvider(trackedId));
    final riderLocation = riderLocationAsync.value;

    return Scaffold(
      appBar: AppBar(title: const Text('Live Tracking')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          if (!config.isMapsConfigured) ...[
            const AppPreviewBanner(
              message:
                  'Google Maps API key not configured — see GOOGLE_MAPS_SETUP.md.',
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          Container(
            height: 240,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              border: Border.all(color: theme.colorScheme.outline),
            ),
            child: config.isMapsConfigured
                ? GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: riderLocation != null
                          ? LatLng(
                              riderLocation.coordinates.latitude,
                              riderLocation.coordinates.longitude,
                            )
                          : const LatLng(31.5204, 74.3587),
                      zoom: 14,
                    ),
                    markers: {
                      if (riderLocation != null)
                        Marker(
                          markerId: const MarkerId('rider'),
                          position: LatLng(
                            riderLocation.coordinates.latitude,
                            riderLocation.coordinates.longitude,
                          ),
                          infoWindow: const InfoWindow(title: 'Assigned Rider'),
                        ),
                    },
                    myLocationButtonEnabled: false,
                  )
                : Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.map_outlined,
                            size: 48,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Google Maps Ready for API Key',
                            style: theme.textTheme.titleMedium,
                          ),
                          Text(
                            'Configure MAPS_API_KEY in Android & --dart-define to display live map & rider marker.',
                            style: theme.textTheme.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      activeOrder.trackingCode,
                      style: theme.textTheme.titleMedium,
                    ),
                    AppStatusBadge(status: activeOrder.status),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  riderLocation != null
                      ? 'Live GPS: ${riderLocation.coordinates.latitude.toStringAsFixed(4)}, ${riderLocation.coordinates.longitude.toStringAsFixed(4)}'
                      : 'Estimated Arrival: ${activeOrder.etaLabel ?? 'Pending'}',
                  style: theme.textTheme.bodyLarge,
                ),
                Text(
                  'Assigned Rider: ${activeOrder.riderName ?? 'Pending'}',
                  style: theme.textTheme.bodyMedium,
                ),
                const Divider(height: AppSpacing.lg),
                const _TimelineStep(
                  label: 'Order Confirmed',
                  time: '10:15 AM',
                  completed: true,
                ),
                const _TimelineStep(
                  label: 'Picked Up by Rider',
                  time: '10:28 AM',
                  completed: true,
                ),
                const _TimelineStep(
                  label: 'In Transit to Destination',
                  time: 'Active',
                  completed: true,
                ),
                const _TimelineStep(
                  label: 'Delivered & Proof Captured',
                  time: 'Pending',
                  completed: false,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.label,
    required this.time,
    required this.completed,
  });

  final String label;
  final String time;
  final bool completed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        children: [
          Icon(
            completed ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 18,
            color: completed ? AppColors.success : theme.colorScheme.outline,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
          Text(time, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
