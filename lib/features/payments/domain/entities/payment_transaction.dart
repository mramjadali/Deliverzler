/// Supported payment methods, including Pakistan gateways & Cash on Delivery.
///
/// Online gateways require merchant onboarding and backend webhook verification.
enum PaymentProviderType {
  cashOnDelivery('Cash on Delivery'),
  safepay('Safepay (Pakistan)'),
  payfastPakistan('PayFast Pakistan'),
  jazzCash('JazzCash'),
  easypaisa('Easypaisa');

  const PaymentProviderType(this.displayName);

  final String displayName;

  bool get requiresOnlineVerification =>
      this != PaymentProviderType.cashOnDelivery;
}

enum PaymentStatus {
  pending('Pending'),
  authorized('Authorized'),
  paid('Paid'),
  failed('Failed'),
  refunded('Refunded');

  const PaymentStatus(this.label);

  final String label;

  static PaymentStatus fromString(String? value) {
    return PaymentStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => PaymentStatus.pending,
    );
  }
}

/// Payment transaction domain entity.
///
/// Never stores card numbers, CVVs, or provider secrets.
class PaymentTransaction {
  const PaymentTransaction({
    required this.id,
    required this.deliveryId,
    required this.customerId,
    required this.amount,
    required this.currency,
    required this.provider,
    required this.status,
    required this.idempotencyKey,
    required this.createdAt,
    this.transactionReference,
  });

  final String id;
  final String deliveryId;
  final String customerId;
  final double amount;
  final String currency;
  final PaymentProviderType provider;
  final PaymentStatus status;
  final String idempotencyKey;
  final DateTime createdAt;
  final String? transactionReference;
}

/// Contract for payment initiation and server-verified status tracking.
abstract interface class PaymentRepository {
  Future<PaymentTransaction> initiatePayment({
    required String deliveryId,
    required String customerId,
    required double amount,
    required String currency,
    required PaymentProviderType provider,
    required String idempotencyKey,
  });

  Stream<List<PaymentTransaction>> watchCustomerPayments(String customerId);

  Future<PaymentTransaction?> getPaymentForDelivery(String deliveryId);
}
