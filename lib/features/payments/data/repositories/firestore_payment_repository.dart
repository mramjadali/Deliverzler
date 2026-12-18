import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:deliverzler/features/payments/domain/entities/payment_transaction.dart';

/// Firestore payment repository.
///
/// Client initiation creates a `pending` payment record with an idempotency key;
/// authoritative `paid` / `failed` / `refunded` updates are written only by
/// trusted backend webhooks in Cloud Functions.
class FirestorePaymentRepository implements PaymentRepository {
  FirestorePaymentRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _payments =>
      _firestore.collection('payments');

  @override
  Future<PaymentTransaction> initiatePayment({
    required String deliveryId,
    required String customerId,
    required double amount,
    required String currency,
    required PaymentProviderType provider,
    required String idempotencyKey,
  }) async {
    // Prevent duplicate payment initiation using idempotencyKey
    final existing = await _payments
        .where('idempotencyKey', isEqualTo: idempotencyKey)
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) {
      return _fromDoc(existing.docs.first);
    }

    final docRef = _payments.doc();
    await docRef.set({
      'deliveryId': deliveryId,
      'customerId': customerId,
      'amount': amount,
      'currency': currency,
      'provider': provider.name,
      'status': PaymentStatus.pending.name,
      'idempotencyKey': idempotencyKey,
      'createdAt': FieldValue.serverTimestamp(),
    });

    final created = await docRef.get();
    return _fromDoc(created);
  }

  @override
  Stream<List<PaymentTransaction>> watchCustomerPayments(String customerId) {
    return _payments
        .where('customerId', isEqualTo: customerId)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snap) => snap.docs.map(_fromDoc).toList());
  }

  @override
  Future<PaymentTransaction?> getPaymentForDelivery(String deliveryId) async {
    final snap = await _payments
        .where('deliveryId', isEqualTo: deliveryId)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return _fromDoc(snap.docs.first);
  }

  PaymentTransaction _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final ts = data['createdAt'];
    final providerName = data['provider'] as String?;
    return PaymentTransaction(
      id: doc.id,
      deliveryId: (data['deliveryId'] as String?) ?? '',
      customerId: (data['customerId'] as String?) ?? '',
      amount: (data['amount'] as num?)?.toDouble() ?? 0.0,
      currency: (data['currency'] as String?) ?? 'PKR',
      provider: PaymentProviderType.values.firstWhere(
        (p) => p.name == providerName,
        orElse: () => PaymentProviderType.cashOnDelivery,
      ),
      status: PaymentStatus.fromString(data['status'] as String?),
      idempotencyKey: (data['idempotencyKey'] as String?) ?? '',
      transactionReference: data['transactionReference'] as String?,
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }
}
