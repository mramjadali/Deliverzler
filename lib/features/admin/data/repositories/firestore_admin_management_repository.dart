import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:deliverzler/features/admin/domain/entities/rider_profile.dart';
import 'package:deliverzler/features/authentication/data/models/user_model.dart';
import 'package:deliverzler/features/authentication/domain/entities/app_user.dart';

/// Cloud Firestore implementation of [AdminManagementRepository].
class FirestoreAdminManagementRepository implements AdminManagementRepository {
  FirestoreAdminManagementRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  @override
  Stream<List<RiderProfile>> watchRiders() {
    return _users
        .where('role', isEqualTo: 'rider')
        .snapshots()
        .map(
          (snap) => snap.docs.map((doc) {
            final data = doc.data();
            final user = UserModel.fromFirestore(doc);
            return RiderProfile(
              uid: user.uid,
              fullName: user.fullName,
              email: user.email,
              phoneNumber: user.phoneNumber,
              accountStatus: user.accountStatus,
              isAvailable: (data['isAvailable'] as bool?) ?? false,
              vehicleInfo:
                  (data['vehicleInfo'] as String?) ?? 'Standard Vehicle',
              completedDeliveries: (data['completedDeliveries'] as int?) ?? 0,
            );
          }).toList(),
        );
  }

  @override
  Stream<List<AppUser>> watchCustomers() {
    return _users
        .where('role', isEqualTo: 'customer')
        .snapshots()
        .map((snap) => snap.docs.map(UserModel.fromFirestore).toList());
  }

  @override
  Future<void> approveRider({
    required String riderId,
    required String adminId,
  }) async {
    await _users.doc(riderId).update({
      'accountStatus': AccountStatus.active.toFirestoreValue(),
      'approvedBy': adminId,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> suspendRider({
    required String riderId,
    required String adminId,
  }) async {
    await _users.doc(riderId).update({
      'accountStatus': AccountStatus.suspended.toFirestoreValue(),
      'isAvailable': false,
      'suspendedBy': adminId,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> setRiderAvailability({
    required String riderId,
    required bool isAvailable,
  }) async {
    await _users.doc(riderId).update({
      'isAvailable': isAvailable,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
