/// Configurable pricing rules managed by Administrators.
class DeliveryPricingConfig {
  const DeliveryPricingConfig({
    this.baseFee = 150.0,
    this.perKmRate = 35.0,
    this.perKgRate = 40.0,
    this.expressSurcharge = 120.0,
    this.prioritySurcharge = 250.0,
    this.fragileSurcharge = 75.0,
    this.serviceFee = 30.0,
    this.discountPercent = 0.0,
    this.currency = 'PKR',
  });

  final double baseFee;
  final double perKmRate;
  final double perKgRate;
  final double expressSurcharge;
  final double prioritySurcharge;
  final double fragileSurcharge;
  final double serviceFee;
  final double discountPercent;
  final String currency;

  Map<String, dynamic> toMap() => {
    'baseFee': baseFee,
    'perKmRate': perKmRate,
    'perKgRate': perKgRate,
    'expressSurcharge': expressSurcharge,
    'prioritySurcharge': prioritySurcharge,
    'fragileSurcharge': fragileSurcharge,
    'serviceFee': serviceFee,
    'discountPercent': discountPercent,
    'currency': currency,
  };

  factory DeliveryPricingConfig.fromMap(Map<String, dynamic> map) {
    return DeliveryPricingConfig(
      baseFee: (map['baseFee'] as num?)?.toDouble() ?? 150.0,
      perKmRate: (map['perKmRate'] as num?)?.toDouble() ?? 35.0,
      perKgRate: (map['perKgRate'] as num?)?.toDouble() ?? 40.0,
      expressSurcharge: (map['expressSurcharge'] as num?)?.toDouble() ?? 120.0,
      prioritySurcharge:
          (map['prioritySurcharge'] as num?)?.toDouble() ?? 250.0,
      fragileSurcharge: (map['fragileSurcharge'] as num?)?.toDouble() ?? 75.0,
      serviceFee: (map['serviceFee'] as num?)?.toDouble() ?? 30.0,
      discountPercent: (map['discountPercent'] as num?)?.toDouble() ?? 0.0,
      currency: (map['currency'] as String?) ?? 'PKR',
    );
  }
}

/// Itemized price breakdown.
///
/// Client-side calculations always set [isAuthoritative] to `false`.
/// The backend Cloud Function computes and stores the authoritative price.
class DeliveryPriceBreakdown {
  const DeliveryPriceBreakdown({
    required this.baseFee,
    required this.distanceCharge,
    required this.weightSurcharge,
    required this.speedSurcharge,
    required this.fragileSurcharge,
    required this.serviceFee,
    required this.discountAmount,
    required this.total,
    required this.currency,
    this.isAuthoritative = false,
  });

  final double baseFee;
  final double distanceCharge;
  final double weightSurcharge;
  final double speedSurcharge;
  final double fragileSurcharge;
  final double serviceFee;
  final double discountAmount;
  final double total;
  final String currency;
  final bool isAuthoritative;
}

/// Pure monetary calculation engine using integer-paisa/cents rounding.
abstract final class DeliveryPricingEngine {
  static double _roundMoney(double value) => (value * 100).round() / 100.0;

  static DeliveryPriceBreakdown calculateEstimate({
    required DeliveryPricingConfig config,
    required double distanceKm,
    required double weightKg,
    required String deliverySpeed,
    required bool isFragile,
  }) {
    final safeDistance = distanceKm < 0 ? 0.0 : distanceKm;
    final safeWeight = weightKg < 0 ? 0.0 : weightKg;

    final distanceCharge = _roundMoney(safeDistance * config.perKmRate);
    final weightSurcharge = _roundMoney(safeWeight * config.perKgRate);
    final speedSurcharge = switch (deliverySpeed) {
      'Priority (2-Hour)' => config.prioritySurcharge,
      'Express (Same Day)' => config.expressSurcharge,
      _ => 0.0,
    };
    final fragileCharge = isFragile ? config.fragileSurcharge : 0.0;

    final subtotal = _roundMoney(
      config.baseFee +
          distanceCharge +
          weightSurcharge +
          speedSurcharge +
          fragileCharge +
          config.serviceFee,
    );

    final clampedDiscount = config.discountPercent.clamp(0.0, 100.0);
    final discountAmount = _roundMoney(subtotal * (clampedDiscount / 100.0));
    final total = _roundMoney(
      (subtotal - discountAmount).clamp(0.0, double.infinity),
    );

    return DeliveryPriceBreakdown(
      baseFee: config.baseFee,
      distanceCharge: distanceCharge,
      weightSurcharge: weightSurcharge,
      speedSurcharge: speedSurcharge,
      fragileSurcharge: fragileCharge,
      serviceFee: config.serviceFee,
      discountAmount: discountAmount,
      total: total,
      currency: config.currency,
      isAuthoritative: false,
    );
  }
}
