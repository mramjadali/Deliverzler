import 'package:deliverzler/features/delivery/domain/entities/delivery_order.dart';

enum LocationPermissionState { granted, denied, deniedForever, serviceDisabled }

/// Domain contract for device GPS, permissions, and reverse geocoding.
abstract interface class LocationService {
  Future<LocationPermissionState> ensurePermission();

  Future<GeoCoordinates> getCurrentCoordinates();

  Stream<GeoCoordinates> watchCoordinates({int distanceFilterMeters = 25});

  Future<String?> reverseGeocode(GeoCoordinates coordinates);
}
