import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:deliverzler/features/location/domain/entities/saved_address.dart';

/// Cloud Firestore implementation of [SavedAddressRepository].
class FirestoreSavedAddressRepository implements SavedAddressRepository {
  FirestoreSavedAddressRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _addresses(String userId) =>
      _firestore.collection('users').doc(userId).collection('addresses');

  @override
  Stream<List<SavedAddress>> watchAddresses(String userId) {
    return _addresses(userId).snapshots().map(
      (snap) => snap.docs
          .map((doc) => SavedAddress.fromMap(doc.data(), id: doc.id))
          .toList(),
    );
  }

  @override
  Future<SavedAddress> addAddress(SavedAddress address) async {
    final docRef = _addresses(address.userId).doc();
    if (address.isDefault) {
      await _clearDefault(address.userId);
    }
    await docRef.set(address.toMap());
    return SavedAddress(
      id: docRef.id,
      userId: address.userId,
      label: address.label,
      street: address.street,
      city: address.city,
      contactName: address.contactName,
      contactPhone: address.contactPhone,
      coordinates: address.coordinates,
      isDefault: address.isDefault,
    );
  }

  @override
  Future<void> updateAddress(SavedAddress address) async {
    if (address.isDefault) {
      await _clearDefault(address.userId);
    }
    await _addresses(address.userId).doc(address.id).update(address.toMap());
  }

  @override
  Future<void> deleteAddress({
    required String userId,
    required String addressId,
  }) async {
    await _addresses(userId).doc(addressId).delete();
  }

  @override
  Future<void> setDefaultAddress({
    required String userId,
    required String addressId,
  }) async {
    await _clearDefault(userId);
    await _addresses(userId).doc(addressId).update({'isDefault': true});
  }

  Future<void> _clearDefault(String userId) async {
    final existingDefaults = await _addresses(
      userId,
    ).where('isDefault', isEqualTo: true).get();
    for (final doc in existingDefaults.docs) {
      await doc.reference.update({'isDefault': false});
    }
  }
}
