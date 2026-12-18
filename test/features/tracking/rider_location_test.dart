import 'package:deliverzler/features/delivery/domain/entities/delivery_order.dart';
import 'package:deliverzler/features/tracking/domain/entities/rider_location.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RiderLocation', () {
    test('serializes and deserializes coordinates accurately', () {
      final location = RiderLocation(
        deliveryId: 'ord-1',
        riderId: 'rid-1',
        coordinates: const GeoCoordinates(
          latitude: 31.5204,
          longitude: 74.3587,
        ),
        updatedAt: DateTime(2026, 12, 19),
        heading: 90.0,
        speedMps: 8.5,
      );

      final map = location.toFirestoreMap();
      expect(map['latitude'], 31.5204);
      expect(map['longitude'], 74.3587);
      expect(map['riderId'], 'rid-1');

      final restored = RiderLocation.fromMap({
        'riderId': 'rid-1',
        'latitude': 31.5204,
        'longitude': 74.3587,
        'heading': 90.0,
        'speedMps': 8.5,
        'updatedAt': '2026-12-19T00:00:00.000',
      }, deliveryId: 'ord-1');

      expect(restored.deliveryId, 'ord-1');
      expect(restored.coordinates.latitude, 31.5204);
      expect(restored.coordinates.longitude, 74.3587);
      expect(restored.heading, 90.0);
    });
  });
}
