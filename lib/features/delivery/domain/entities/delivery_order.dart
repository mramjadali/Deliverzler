import 'package:deliverzler/features/delivery/domain/entities/delivery_status.dart';
import 'package:deliverzler/shared/models/user_role.dart';

/// Immutable geographic coordinates.
class GeoCoordinates {
  const GeoCoordinates({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  Map<String, dynamic> toMap() => {
    'latitude': latitude,
    'longitude': longitude,
  };

  factory GeoCoordinates.fromMap(Map<String, dynamic> map) {
    return GeoCoordinates(
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

/// Audit entry for every delivery status transition.
class DeliveryStatusEvent {
  const DeliveryStatusEvent({
    required this.status,
    required this.actorId,
    required this.actorRole,
    required this.timestamp,
    this.note,
  });

  final DeliveryStatus status;
  final String actorId;
  final UserRole actorRole;
  final DateTime timestamp;
  final String? note;

  Map<String, dynamic> toMap() => {
    'status': status.name,
    'actorId': actorId,
    'actorRole': actorRole.name,
    'timestamp': timestamp.toIso8601String(),
    if (note != null) 'note': note,
  };

  factory DeliveryStatusEvent.fromMap(Map<String, dynamic> map) {
    final roleName = map['actorRole'] as String?;
    return DeliveryStatusEvent(
      status: DeliveryStatus.fromString(map['status'] as String?),
      actorId: (map['actorId'] as String?) ?? '',
      actorRole: UserRole.values.firstWhere(
        (r) => r.name == roleName,
        orElse: () => UserRole.customer,
      ),
      timestamp:
          DateTime.tryParse((map['timestamp'] as String?) ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      note: map['note'] as String?,
    );
  }
}

/// Core Delivery Order domain entity.
class DeliveryOrder {
  const DeliveryOrder({
    required this.id,
    required this.trackingCode,
    required this.customerId,
    required this.pickupAddress,
    required this.destinationAddress,
    required this.recipientName,
    required this.recipientPhone,
    required this.parcelDescription,
    required this.parcelCategory,
    required this.parcelWeightKg,
    required this.deliverySpeed,
    required this.deliveryFee,
    required this.currency,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.assignedRiderId,
    this.assignedRiderName,
    this.pickupCoordinates,
    this.destinationCoordinates,
    this.deliveryInstructions,
    this.scheduledDeliveryTime,
    this.estimatedDeliveryTime,
    this.completedAt,
    this.cancellationReason,
    this.proofOfDeliveryUrl,
    this.statusHistory = const [],
  });

  final String id;
  final String trackingCode;
  final String customerId;
  final String? assignedRiderId;
  final String? assignedRiderName;
  final String pickupAddress;
  final GeoCoordinates? pickupCoordinates;
  final String destinationAddress;
  final GeoCoordinates? destinationCoordinates;
  final String recipientName;
  final String recipientPhone;
  final String parcelDescription;
  final String parcelCategory;
  final double parcelWeightKg;
  final String deliverySpeed;
  final String? deliveryInstructions;
  final double deliveryFee;
  final String currency;
  final String paymentMethod;
  final String paymentStatus;
  final DeliveryStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? scheduledDeliveryTime;
  final DateTime? estimatedDeliveryTime;
  final DateTime? completedAt;
  final String? cancellationReason;
  final String? proofOfDeliveryUrl;
  final List<DeliveryStatusEvent> statusHistory;

  DeliveryOrder copyWith({
    String? assignedRiderId,
    String? assignedRiderName,
    DeliveryStatus? status,
    String? paymentStatus,
    DateTime? updatedAt,
    DateTime? completedAt,
    String? cancellationReason,
    String? proofOfDeliveryUrl,
    List<DeliveryStatusEvent>? statusHistory,
  }) {
    return DeliveryOrder(
      id: id,
      trackingCode: trackingCode,
      customerId: customerId,
      assignedRiderId: assignedRiderId ?? this.assignedRiderId,
      assignedRiderName: assignedRiderName ?? this.assignedRiderName,
      pickupAddress: pickupAddress,
      pickupCoordinates: pickupCoordinates,
      destinationAddress: destinationAddress,
      destinationCoordinates: destinationCoordinates,
      recipientName: recipientName,
      recipientPhone: recipientPhone,
      parcelDescription: parcelDescription,
      parcelCategory: parcelCategory,
      parcelWeightKg: parcelWeightKg,
      deliverySpeed: deliverySpeed,
      deliveryInstructions: deliveryInstructions,
      deliveryFee: deliveryFee,
      currency: currency,
      paymentMethod: paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      scheduledDeliveryTime: scheduledDeliveryTime,
      estimatedDeliveryTime: estimatedDeliveryTime,
      completedAt: completedAt ?? this.completedAt,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      proofOfDeliveryUrl: proofOfDeliveryUrl ?? this.proofOfDeliveryUrl,
      statusHistory: statusHistory ?? this.statusHistory,
    );
  }
}
