import 'package:deliverzler/shared/models/user_role.dart';

/// Controlled delivery order lifecycle states.
enum DeliveryStatus {
  pending('Pending'),
  confirmed('Confirmed'),
  assigned('Assigned'),
  riderArriving('Rider Arriving'),
  pickedUp('Picked Up'),
  inTransit('In Transit'),
  delivered('Delivered'),
  failed('Failed'),
  cancelled('Cancelled');

  const DeliveryStatus(this.label);

  final String label;

  bool get isTerminal =>
      this == DeliveryStatus.delivered ||
      this == DeliveryStatus.failed ||
      this == DeliveryStatus.cancelled;

  bool get isActiveTracking =>
      this == DeliveryStatus.assigned ||
      this == DeliveryStatus.riderArriving ||
      this == DeliveryStatus.pickedUp ||
      this == DeliveryStatus.inTransit;

  static DeliveryStatus fromString(String? value) {
    return DeliveryStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => DeliveryStatus.pending,
    );
  }
}

/// Enforces valid lifecycle transitions and role-based permissions.
abstract final class DeliveryLifecycle {
  static const Map<DeliveryStatus, Set<DeliveryStatus>> _allowedTransitions = {
    DeliveryStatus.pending: {
      DeliveryStatus.confirmed,
      DeliveryStatus.cancelled,
    },
    DeliveryStatus.confirmed: {
      DeliveryStatus.assigned,
      DeliveryStatus.cancelled,
    },
    DeliveryStatus.assigned: {
      DeliveryStatus.riderArriving,
      DeliveryStatus.pickedUp,
      DeliveryStatus.cancelled,
    },
    DeliveryStatus.riderArriving: {
      DeliveryStatus.pickedUp,
      DeliveryStatus.failed,
      DeliveryStatus.cancelled,
    },
    DeliveryStatus.pickedUp: {DeliveryStatus.inTransit, DeliveryStatus.failed},
    DeliveryStatus.inTransit: {DeliveryStatus.delivered, DeliveryStatus.failed},
    DeliveryStatus.delivered: {},
    DeliveryStatus.failed: {},
    DeliveryStatus.cancelled: {},
  };

  static bool canTransition(DeliveryStatus from, DeliveryStatus to) {
    return _allowedTransitions[from]?.contains(to) ?? false;
  }

  static bool canRoleTransition({
    required UserRole role,
    required DeliveryStatus from,
    required DeliveryStatus to,
  }) {
    if (!canTransition(from, to)) return false;

    return switch (role) {
      UserRole.customer =>
        to == DeliveryStatus.cancelled &&
            (from == DeliveryStatus.pending ||
                from == DeliveryStatus.confirmed),
      UserRole.rider =>
        to == DeliveryStatus.riderArriving ||
            to == DeliveryStatus.pickedUp ||
            to == DeliveryStatus.inTransit ||
            to == DeliveryStatus.delivered ||
            to == DeliveryStatus.failed,
      UserRole.admin => true,
    };
  }
}
