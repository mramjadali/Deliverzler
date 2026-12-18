import 'package:deliverzler/features/delivery/domain/entities/delivery_order.dart';
import 'package:deliverzler/features/delivery/domain/entities/delivery_pricing.dart';
import 'package:deliverzler/features/delivery/domain/entities/delivery_status.dart';
import 'package:deliverzler/shared/models/user_role.dart';

/// Input payload for creating a new delivery order.
class CreateDeliveryInput {
  const CreateDeliveryInput({
    required this.customerId,
    required this.pickupAddress,
    required this.destinationAddress,
    required this.recipientName,
    required this.recipientPhone,
    required this.parcelDescription,
    required this.parcelCategory,
    required this.parcelWeightKg,
    required this.deliverySpeed,
    required this.estimatedFee,
    required this.currency,
    required this.paymentMethod,
    this.pickupCoordinates,
    this.destinationCoordinates,
    this.deliveryInstructions,
    this.scheduledDeliveryTime,
  });

  final String customerId;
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
  final double estimatedFee;
  final String currency;
  final String paymentMethod;
  final String? deliveryInstructions;
  final DateTime? scheduledDeliveryTime;
}

/// Domain contract for delivery order lifecycle and pricing operations.
abstract interface class DeliveryRepository {
  Future<DeliveryOrder> createDelivery(CreateDeliveryInput input);

  Future<DeliveryOrder?> getDelivery(String deliveryId);

  Stream<DeliveryOrder?> watchDelivery(String deliveryId);

  Stream<List<DeliveryOrder>> watchCustomerOrders(String customerId);

  Stream<List<DeliveryOrder>> watchRiderAssignments(String riderId);

  Future<List<DeliveryOrder>> fetchAdminOrders({
    DeliveryStatus? statusFilter,
    String? searchQuery,
    int limit = 20,
    String? startAfterId,
  });

  Future<void> updateDeliveryStatus({
    required String deliveryId,
    required DeliveryStatus newStatus,
    required String actorId,
    required UserRole actorRole,
    String? note,
  });

  Future<void> assignRider({
    required String deliveryId,
    required String riderId,
    required String riderName,
    required String adminId,
  });

  Future<void> cancelOrder({
    required String deliveryId,
    required String actorId,
    required UserRole actorRole,
    required String reason,
  });

  Future<DeliveryPricingConfig> getPricingConfig();

  Future<void> updatePricingConfig({
    required DeliveryPricingConfig config,
    required String adminId,
  });
}
