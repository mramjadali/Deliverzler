import 'package:deliverzler/features/authentication/presentation/providers/auth_providers.dart';
import 'package:deliverzler/features/location/data/services/geolocator_location_service.dart';
import 'package:deliverzler/features/location/domain/services/location_service.dart';
import 'package:deliverzler/features/tracking/data/repositories/firestore_tracking_repository.dart';
import 'package:deliverzler/features/tracking/domain/entities/rider_location.dart';
import 'package:deliverzler/shared/providers/app_config_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final locationServiceProvider = Provider<LocationService>((ref) {
  return GeolocatorLocationService();
});

final trackingRepositoryProvider = Provider<TrackingRepository?>((ref) {
  final config = ref.watch(appConfigProvider);
  if (!config.isFirebaseConfigured) return null;
  return FirestoreTrackingRepository(ref.watch(firebaseFirestoreProvider));
});

final deliveryLocationProvider = StreamProvider.family<RiderLocation?, String>((
  ref,
  deliveryId,
) {
  final repo = ref.watch(trackingRepositoryProvider);
  if (repo == null) return const Stream.empty();
  return repo.watchDeliveryLocation(deliveryId);
});
