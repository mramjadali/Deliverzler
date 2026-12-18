import 'package:deliverzler/features/delivery/domain/entities/delivery_order.dart';

/// Customer saved pickup/destination address entity.
class SavedAddress {
  const SavedAddress({
    required this.id,
    required this.userId,
    required this.label,
    required this.street,
    required this.city,
    required this.contactName,
    required this.contactPhone,
    this.coordinates,
    this.isDefault = false,
  });

  final String id;
  final String userId;
  final String label;
  final String street;
  final String city;
  final String contactName;
  final String contactPhone;
  final GeoCoordinates? coordinates;
  final bool isDefault;

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'label': label,
    'street': street,
    'city': city,
    'contactName': contactName,
    'contactPhone': contactPhone,
    if (coordinates != null) 'coordinates': coordinates!.toMap(),
    'isDefault': isDefault,
  };

  factory SavedAddress.fromMap(Map<String, dynamic> map, {required String id}) {
    final coordMap = map['coordinates'] as Map<String, dynamic>?;
    return SavedAddress(
      id: id,
      userId: (map['userId'] as String?) ?? '',
      label: (map['label'] as String?) ?? '',
      street: (map['street'] as String?) ?? '',
      city: (map['city'] as String?) ?? '',
      contactName: (map['contactName'] as String?) ?? '',
      contactPhone: (map['contactPhone'] as String?) ?? '',
      coordinates: coordMap != null ? GeoCoordinates.fromMap(coordMap) : null,
      isDefault: (map['isDefault'] as bool?) ?? false,
    );
  }
}

/// Contract for managing customer-owned saved addresses.
abstract interface class SavedAddressRepository {
  Stream<List<SavedAddress>> watchAddresses(String userId);

  Future<SavedAddress> addAddress(SavedAddress address);

  Future<void> updateAddress(SavedAddress address);

  Future<void> deleteAddress({
    required String userId,
    required String addressId,
  });

  Future<void> setDefaultAddress({
    required String userId,
    required String addressId,
  });
}
