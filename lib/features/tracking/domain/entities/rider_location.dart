import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:deliverzler/features/delivery/domain/entities/delivery_order.dart';

/// Current GPS coordinates published by an authorized rider for an active order.
class RiderLocation {
  const RiderLocation({
    required this.deliveryId,
    required this.riderId,
    required this.coordinates,
    required this.updatedAt,
    this.heading,
    this.speedMps,
  });

  final String deliveryId;
  final String riderId;
  final GeoCoordinates coordinates;
  final DateTime updatedAt;
  final double? heading;
  final double? speedMps;

  Map<String, dynamic> toFirestoreMap() => {
    'deliveryId': deliveryId,
    'riderId': riderId,
    'latitude': coordinates.latitude,
    'longitude': coordinates.longitude,
    if (heading != null) 'heading': heading,
    if (speedMps != null) 'speedMps': speedMps,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  factory RiderLocation.fromMap(
    Map<String, dynamic> map, {
    required String deliveryId,
  }) {
    final ts = map['updatedAt'];
    return RiderLocation(
      deliveryId: deliveryId,
      riderId: (map['riderId'] as String?) ?? '',
      coordinates: GeoCoordinates(
        latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
        longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      ),
      updatedAt: ts is Timestamp
          ? ts.toDate()
          : (DateTime.tryParse((ts as String?) ?? '') ?? DateTime.now()),
      heading: (map['heading'] as num?)?.toDouble(),
      speedMps: (map['speedMps'] as num?)?.toDouble(),
    );
  }
}

/// Contract for publishing and observing live delivery GPS coordinates.
abstract interface class TrackingRepository {
  Future<void> publishRiderLocation(RiderLocation location);

  Stream<RiderLocation?> watchDeliveryLocation(String deliveryId);
}
