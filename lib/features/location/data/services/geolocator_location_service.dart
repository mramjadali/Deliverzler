import 'package:deliverzler/core/exceptions/app_exceptions.dart';
import 'package:deliverzler/features/delivery/domain/entities/delivery_order.dart';
import 'package:deliverzler/features/location/domain/services/location_service.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

/// Geolocator + Geocoding implementation of [LocationService].
class GeolocatorLocationService implements LocationService {
  @override
  Future<LocationPermissionState> ensurePermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return LocationPermissionState.serviceDisabled;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    return switch (permission) {
      LocationPermission.always ||
      LocationPermission.whileInUse => LocationPermissionState.granted,
      LocationPermission.deniedForever => LocationPermissionState.deniedForever,
      LocationPermission.denied ||
      LocationPermission.unableToDetermine => LocationPermissionState.denied,
    };
  }

  @override
  Future<GeoCoordinates> getCurrentCoordinates() async {
    final state = await ensurePermission();
    if (state != LocationPermissionState.granted) {
      throw PermissionException(_permissionMessage(state), code: state.name);
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
    return GeoCoordinates(
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }

  @override
  Stream<GeoCoordinates> watchCoordinates({int distanceFilterMeters = 25}) {
    return Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: distanceFilterMeters,
      ),
    ).map(
      (pos) => GeoCoordinates(latitude: pos.latitude, longitude: pos.longitude),
    );
  }

  @override
  Future<String?> reverseGeocode(GeoCoordinates coordinates) async {
    try {
      final placemarks = await Geocoding().placemarkFromCoordinates(
        coordinates.latitude,
        coordinates.longitude,
      );
      if (placemarks.isEmpty) return null;
      final place = placemarks.first;
      final parts = [
        place.street,
        place.locality,
        place.administrativeArea,
      ].where((p) => p != null && p.trim().isNotEmpty).cast<String>();
      return parts.isEmpty ? null : parts.join(', ');
    } catch (_) {
      return null;
    }
  }

  String _permissionMessage(LocationPermissionState state) {
    return switch (state) {
      LocationPermissionState.serviceDisabled =>
        'Location services are disabled. Please enable GPS in device settings.',
      LocationPermissionState.deniedForever =>
        'Location permission is permanently denied. Enable it in app settings.',
      LocationPermissionState.denied =>
        'Location permission is required to determine your position.',
      LocationPermissionState.granted => '',
    };
  }
}
