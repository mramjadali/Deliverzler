import 'package:deliverzler/features/delivery/domain/entities/delivery_pricing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DeliveryPricingEngine', () {
    test('calculates itemized estimate and marks it non-authoritative', () {
      const config = DeliveryPricingConfig(
        baseFee: 100.0,
        perKmRate: 20.0,
        perKgRate: 10.0,
        expressSurcharge: 50.0,
        fragileSurcharge: 25.0,
        serviceFee: 15.0,
        discountPercent: 10.0,
        currency: 'PKR',
      );

      final breakdown = DeliveryPricingEngine.calculateEstimate(
        config: config,
        distanceKm: 5.0, // 100
        weightKg: 2.0, // 20
        deliverySpeed: 'Express (Same Day)', // 50
        isFragile: true, // 25
      );
      // subtotal = 100 + 100 + 20 + 50 + 25 + 15 = 310
      // 10% discount = 31 => total = 279
      expect(breakdown.distanceCharge, 100.0);
      expect(breakdown.weightSurcharge, 20.0);
      expect(breakdown.speedSurcharge, 50.0);
      expect(breakdown.fragileSurcharge, 25.0);
      expect(breakdown.discountAmount, 31.0);
      expect(breakdown.total, 279.0);
      expect(breakdown.currency, 'PKR');
      expect(breakdown.isAuthoritative, isFalse);
    });

    test('clamps negative inputs safely', () {
      const config = DeliveryPricingConfig(baseFee: 100.0, serviceFee: 0.0);
      final breakdown = DeliveryPricingEngine.calculateEstimate(
        config: config,
        distanceKm: -10.0,
        weightKg: -5.0,
        deliverySpeed: 'Standard',
        isFragile: false,
      );
      expect(breakdown.distanceCharge, 0.0);
      expect(breakdown.weightSurcharge, 0.0);
      expect(breakdown.total, 100.0);
    });
  });
}
