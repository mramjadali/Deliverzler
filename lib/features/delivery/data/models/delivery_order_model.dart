import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:deliverzler/features/delivery/domain/entities/delivery_order.dart';
import 'package:deliverzler/features/delivery/domain/entities/delivery_status.dart';

/// Firestore serialization model for [DeliveryOrder].
class DeliveryOrderModel extends DeliveryOrder {
  const DeliveryOrderModel({
    required super.id,
    required super.trackingCode,
    required super.customerId,
    required super.pickupAddress,
    required super.destinationAddress,
    required super.recipientName,
    required super.recipientPhone,
    required super.parcelDescription,
    required super.parcelCategory,
    required super.parcelWeightKg,
    required super.deliverySpeed,
    required super.deliveryFee,
    required super.currency,
    required super.paymentMethod,
    required super.paymentStatus,
    required super.status,
    required super.createdAt,
    required super.updatedAt,
    super.assignedRiderId,
    super.assignedRiderName,
    super.pickupCoordinates,
    super.destinationCoordinates,
    super.deliveryInstructions,
    super.scheduledDeliveryTime,
    super.estimatedDeliveryTime,
    super.completedAt,
    super.cancellationReason,
    super.proofOfDeliveryUrl,
    super.statusHistory,
  });

  factory DeliveryOrderModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return DeliveryOrderModel.fromMap(data, id: doc.id);
  }

  factory DeliveryOrderModel.fromMap(
    Map<String, dynamic> map, {
    required String id,
  }) {
    final pickupCoordMap = map['pickupCoordinates'] as Map<String, dynamic>?;
    final destCoordMap = map['destinationCoordinates'] as Map<String, dynamic>?;
    final historyList = (map['statusHistory'] as List<dynamic>?) ?? const [];

    return DeliveryOrderModel(
      id: id,
      trackingCode: (map['trackingCode'] as String?) ?? 'DLV-$id',
      customerId: (map['customerId'] as String?) ?? '',
      assignedRiderId: map['assignedRiderId'] as String?,
      assignedRiderName: map['assignedRiderName'] as String?,
      pickupAddress: (map['pickupAddress'] as String?) ?? '',
      pickupCoordinates: pickupCoordMap != null
          ? GeoCoordinates.fromMap(pickupCoordMap)
          : null,
      destinationAddress: (map['destinationAddress'] as String?) ?? '',
      destinationCoordinates: destCoordMap != null
          ? GeoCoordinates.fromMap(destCoordMap)
          : null,
      recipientName: (map['recipientName'] as String?) ?? '',
      recipientPhone: (map['recipientPhone'] as String?) ?? '',
      parcelDescription: (map['parcelDescription'] as String?) ?? '',
      parcelCategory: (map['parcelCategory'] as String?) ?? 'Box / Package',
      parcelWeightKg: (map['parcelWeightKg'] as num?)?.toDouble() ?? 0.0,
      deliverySpeed: (map['deliverySpeed'] as String?) ?? 'Standard',
      deliveryInstructions: map['deliveryInstructions'] as String?,
      deliveryFee: (map['deliveryFee'] as num?)?.toDouble() ?? 0.0,
      currency: (map['currency'] as String?) ?? 'PKR',
      paymentMethod: (map['paymentMethod'] as String?) ?? 'cashOnDelivery',
      paymentStatus: (map['paymentStatus'] as String?) ?? 'pending',
      status: DeliveryStatus.fromString(map['status'] as String?),
      createdAt: _parseTimestamp(map['createdAt']) ?? DateTime.now(),
      updatedAt: _parseTimestamp(map['updatedAt']) ?? DateTime.now(),
      scheduledDeliveryTime: _parseTimestamp(map['scheduledDeliveryTime']),
      estimatedDeliveryTime: _parseTimestamp(map['estimatedDeliveryTime']),
      completedAt: _parseTimestamp(map['completedAt']),
      cancellationReason: map['cancellationReason'] as String?,
      proofOfDeliveryUrl: map['proofOfDeliveryUrl'] as String?,
      statusHistory: historyList
          .whereType<Map<String, dynamic>>()
          .map(DeliveryStatusEvent.fromMap)
          .toList(),
    );
  }

  static DateTime? _parseTimestamp(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
