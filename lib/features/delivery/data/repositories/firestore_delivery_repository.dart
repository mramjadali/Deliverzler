import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:deliverzler/core/exceptions/app_exceptions.dart';
import 'package:deliverzler/features/delivery/data/models/delivery_order_model.dart';
import 'package:deliverzler/features/delivery/domain/entities/delivery_order.dart';
import 'package:deliverzler/features/delivery/domain/entities/delivery_pricing.dart';
import 'package:deliverzler/features/delivery/domain/entities/delivery_status.dart';
import 'package:deliverzler/features/delivery/domain/repositories/delivery_repository.dart';
import 'package:deliverzler/shared/models/user_role.dart';

/// Cloud Firestore implementation of [DeliveryRepository].
class FirestoreDeliveryRepository implements DeliveryRepository {
  FirestoreDeliveryRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _deliveries =>
      _firestore.collection('deliveries');

  DocumentReference<Map<String, dynamic>> get _pricingDoc =>
      _firestore.collection('pricing_config').doc('default');

  @override
  Future<DeliveryOrder> createDelivery(CreateDeliveryInput input) async {
    try {
      final docRef = _deliveries.doc();
      final now = DateTime.now();
      final trackingCode =
          'DLV-${now.year}-${docRef.id.substring(0, 6).toUpperCase()}';

      final initialEvent = DeliveryStatusEvent(
        status: DeliveryStatus.pending,
        actorId: input.customerId,
        actorRole: UserRole.customer,
        timestamp: now,
        note: 'Order created (client estimate; pending backend validation).',
      );

      final payload = <String, dynamic>{
        'trackingCode': trackingCode,
        'customerId': input.customerId,
        'assignedRiderId': null,
        'assignedRiderName': null,
        'pickupAddress': input.pickupAddress,
        'pickupCoordinates': input.pickupCoordinates?.toMap(),
        'destinationAddress': input.destinationAddress,
        'destinationCoordinates': input.destinationCoordinates?.toMap(),
        'recipientName': input.recipientName,
        'recipientPhone': input.recipientPhone,
        'parcelDescription': input.parcelDescription,
        'parcelCategory': input.parcelCategory,
        'parcelWeightKg': input.parcelWeightKg,
        'deliverySpeed': input.deliverySpeed,
        'deliveryInstructions': input.deliveryInstructions,
        'deliveryFee': input.estimatedFee,
        'currency': input.currency,
        'paymentMethod': input.paymentMethod,
        'paymentStatus': 'pending',
        'status': DeliveryStatus.pending.name,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        if (input.scheduledDeliveryTime != null)
          'scheduledDeliveryTime': Timestamp.fromDate(
            input.scheduledDeliveryTime!,
          ),
        'statusHistory': [initialEvent.toMap()],
      };

      await docRef.set(payload);
      final created = await docRef.get();
      return DeliveryOrderModel.fromFirestore(created);
    } on FirebaseException catch (e) {
      throw ServerException(
        'Failed to create delivery order.',
        code: e.code,
        cause: e,
      );
    }
  }

  @override
  Future<DeliveryOrder?> getDelivery(String deliveryId) async {
    final doc = await _deliveries.doc(deliveryId).get();
    if (!doc.exists) return null;
    return DeliveryOrderModel.fromFirestore(doc);
  }

  @override
  Stream<DeliveryOrder?> watchDelivery(String deliveryId) {
    return _deliveries.doc(deliveryId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return DeliveryOrderModel.fromFirestore(doc);
    });
  }

  @override
  Stream<List<DeliveryOrder>> watchCustomerOrders(String customerId) {
    return _deliveries
        .where('customerId', isEqualTo: customerId)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map(
          (snap) => snap.docs.map(DeliveryOrderModel.fromFirestore).toList(),
        );
  }

  @override
  Stream<List<DeliveryOrder>> watchRiderAssignments(String riderId) {
    return _deliveries
        .where('assignedRiderId', isEqualTo: riderId)
        .orderBy('updatedAt', descending: true)
        .limit(50)
        .snapshots()
        .map(
          (snap) => snap.docs.map(DeliveryOrderModel.fromFirestore).toList(),
        );
  }

  @override
  Future<List<DeliveryOrder>> fetchAdminOrders({
    DeliveryStatus? statusFilter,
    String? searchQuery,
    int limit = 20,
    String? startAfterId,
  }) async {
    Query<Map<String, dynamic>> query = _deliveries.orderBy(
      'createdAt',
      descending: true,
    );

    if (statusFilter != null) {
      query = query.where('status', isEqualTo: statusFilter.name);
    }

    if (startAfterId != null) {
      final cursor = await _deliveries.doc(startAfterId).get();
      if (cursor.exists) {
        query = query.startAfterDocument(cursor);
      }
    }

    final snap = await query.limit(limit).get();
    final orders = snap.docs.map(DeliveryOrderModel.fromFirestore).toList();

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = searchQuery.trim().toLowerCase();
      return orders.where((o) {
        return o.trackingCode.toLowerCase().contains(q) ||
            o.recipientName.toLowerCase().contains(q) ||
            o.destinationAddress.toLowerCase().contains(q);
      }).toList();
    }
    return orders;
  }

  @override
  Future<void> updateDeliveryStatus({
    required String deliveryId,
    required DeliveryStatus newStatus,
    required String actorId,
    required UserRole actorRole,
    String? note,
  }) async {
    await _firestore.runTransaction((tx) async {
      final docRef = _deliveries.doc(deliveryId);
      final snap = await tx.get(docRef);
      if (!snap.exists) {
        throw const ServerException(
          'Delivery order not found.',
          code: 'not-found',
        );
      }

      final current = DeliveryOrderModel.fromFirestore(snap);
      if (!DeliveryLifecycle.canRoleTransition(
        role: actorRole,
        from: current.status,
        to: newStatus,
      )) {
        throw PermissionException(
          'Transition from ${current.status.label} to ${newStatus.label} is not permitted for ${actorRole.displayName}.',
          code: 'invalid-transition',
        );
      }

      final event = DeliveryStatusEvent(
        status: newStatus,
        actorId: actorId,
        actorRole: actorRole,
        timestamp: DateTime.now(),
        note: note,
      );

      final updatedHistory = [
        ...current.statusHistory,
        event,
      ].map((e) => e.toMap()).toList();

      tx.update(docRef, {
        'status': newStatus.name,
        'updatedAt': FieldValue.serverTimestamp(),
        if (newStatus == DeliveryStatus.delivered)
          'completedAt': FieldValue.serverTimestamp(),
        'statusHistory': updatedHistory,
      });
    });
  }

  @override
  Future<void> assignRider({
    required String deliveryId,
    required String riderId,
    required String riderName,
    required String adminId,
  }) async {
    await _firestore.runTransaction((tx) async {
      final orderRef = _deliveries.doc(deliveryId);
      final riderRef = _firestore.collection('users').doc(riderId);

      final orderSnap = await tx.get(orderRef);
      final riderSnap = await tx.get(riderRef);

      if (!orderSnap.exists) {
        throw const ServerException('Delivery order not found.');
      }
      if (!riderSnap.exists) {
        throw const ServerException('Rider account not found.');
      }

      final riderData = riderSnap.data()!;
      if (riderData['role'] != 'rider' ||
          riderData['accountStatus'] != 'active') {
        throw const PermissionException(
          'Only active, approved riders can be assigned.',
        );
      }

      final current = DeliveryOrderModel.fromFirestore(orderSnap);
      if (current.status.isTerminal) {
        throw const PermissionException(
          'Cannot assign a rider to a completed or cancelled order.',
        );
      }

      final event = DeliveryStatusEvent(
        status: DeliveryStatus.assigned,
        actorId: adminId,
        actorRole: UserRole.admin,
        timestamp: DateTime.now(),
        note: 'Assigned to $riderName',
      );

      tx.update(orderRef, {
        'assignedRiderId': riderId,
        'assignedRiderName': riderName,
        'status': DeliveryStatus.assigned.name,
        'updatedAt': FieldValue.serverTimestamp(),
        'statusHistory': [
          ...current.statusHistory.map((e) => e.toMap()),
          event.toMap(),
        ],
      });
    });
  }

  @override
  Future<void> cancelOrder({
    required String deliveryId,
    required String actorId,
    required UserRole actorRole,
    required String reason,
  }) async {
    await _firestore.runTransaction((tx) async {
      final docRef = _deliveries.doc(deliveryId);
      final snap = await tx.get(docRef);
      if (!snap.exists) {
        throw const ServerException('Delivery order not found.');
      }
      final current = DeliveryOrderModel.fromFirestore(snap);
      if (!DeliveryLifecycle.canRoleTransition(
        role: actorRole,
        from: current.status,
        to: DeliveryStatus.cancelled,
      )) {
        throw const PermissionException(
          'This order can no longer be cancelled.',
        );
      }

      final event = DeliveryStatusEvent(
        status: DeliveryStatus.cancelled,
        actorId: actorId,
        actorRole: actorRole,
        timestamp: DateTime.now(),
        note: reason,
      );

      tx.update(docRef, {
        'status': DeliveryStatus.cancelled.name,
        'cancellationReason': reason,
        'updatedAt': FieldValue.serverTimestamp(),
        'statusHistory': [
          ...current.statusHistory.map((e) => e.toMap()),
          event.toMap(),
        ],
      });
    });
  }

  @override
  Future<DeliveryPricingConfig> getPricingConfig() async {
    final doc = await _pricingDoc.get();
    if (!doc.exists || doc.data() == null) {
      return const DeliveryPricingConfig();
    }
    return DeliveryPricingConfig.fromMap(doc.data()!);
  }

  @override
  Future<void> updatePricingConfig({
    required DeliveryPricingConfig config,
    required String adminId,
  }) async {
    await _pricingDoc.set({
      ...config.toMap(),
      'updatedBy': adminId,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
