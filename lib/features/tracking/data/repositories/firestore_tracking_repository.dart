import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:deliverzler/features/tracking/domain/entities/rider_location.dart';

/// Firestore tracking repository storing only `deliveries/{id}/location/current`
/// to avoid unbounded historical GPS writes.
class FirestoreTrackingRepository implements TrackingRepository {
  FirestoreTrackingRepository(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _locationDoc(String deliveryId) =>
      _firestore
          .collection('deliveries')
          .doc(deliveryId)
          .collection('location')
          .doc('current');

  @override
  Future<void> publishRiderLocation(RiderLocation location) async {
    await _locationDoc(location.deliveryId).set(location.toFirestoreMap());
  }

  @override
  Stream<RiderLocation?> watchDeliveryLocation(String deliveryId) {
    return _locationDoc(deliveryId).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return RiderLocation.fromMap(doc.data()!, deliveryId: deliveryId);
    });
  }
}
