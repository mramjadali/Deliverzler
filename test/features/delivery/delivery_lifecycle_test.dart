import 'package:deliverzler/features/delivery/domain/entities/delivery_status.dart';
import 'package:deliverzler/shared/models/user_role.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DeliveryLifecycle', () {
    test('allows valid sequential transitions', () {
      expect(
        DeliveryLifecycle.canTransition(
          DeliveryStatus.pending,
          DeliveryStatus.confirmed,
        ),
        isTrue,
      );
      expect(
        DeliveryLifecycle.canTransition(
          DeliveryStatus.confirmed,
          DeliveryStatus.assigned,
        ),
        isTrue,
      );
      expect(
        DeliveryLifecycle.canTransition(
          DeliveryStatus.inTransit,
          DeliveryStatus.delivered,
        ),
        isTrue,
      );
    });

    test('blocks invalid or terminal transitions', () {
      expect(
        DeliveryLifecycle.canTransition(
          DeliveryStatus.pending,
          DeliveryStatus.delivered,
        ),
        isFalse,
      );
      expect(
        DeliveryLifecycle.canTransition(
          DeliveryStatus.delivered,
          DeliveryStatus.cancelled,
        ),
        isFalse,
      );
    });

    test('enforces role-based transition permissions', () {
      // Customer cannot mark order as delivered
      expect(
        DeliveryLifecycle.canRoleTransition(
          role: UserRole.customer,
          from: DeliveryStatus.inTransit,
          to: DeliveryStatus.delivered,
        ),
        isFalse,
      );
      // Customer can cancel pending order
      expect(
        DeliveryLifecycle.canRoleTransition(
          role: UserRole.customer,
          from: DeliveryStatus.pending,
          to: DeliveryStatus.cancelled,
        ),
        isTrue,
      );
      // Rider can mark inTransit -> delivered
      expect(
        DeliveryLifecycle.canRoleTransition(
          role: UserRole.rider,
          from: DeliveryStatus.inTransit,
          to: DeliveryStatus.delivered,
        ),
        isTrue,
      );
      // Rider cannot confirm pending order
      expect(
        DeliveryLifecycle.canRoleTransition(
          role: UserRole.rider,
          from: DeliveryStatus.pending,
          to: DeliveryStatus.confirmed,
        ),
        isFalse,
      );
    });
  });
}
