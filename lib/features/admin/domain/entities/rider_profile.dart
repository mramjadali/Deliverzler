import 'package:deliverzler/features/authentication/domain/entities/app_user.dart';

/// Admin-facing rider summary & management entity.
class RiderProfile {
  const RiderProfile({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.accountStatus,
    this.isAvailable = false,
    this.vehicleInfo = 'Standard Vehicle',
    this.completedDeliveries = 0,
  });

  final String uid;
  final String fullName;
  final String email;
  final String phoneNumber;
  final AccountStatus accountStatus;
  final bool isAvailable;
  final String vehicleInfo;
  final int completedDeliveries;

  bool get isApproved => accountStatus == AccountStatus.active;
  bool get isPending => accountStatus == AccountStatus.pendingApproval;
  bool get isSuspended => accountStatus == AccountStatus.suspended;
}

/// Contract for admin rider & customer management.
abstract interface class AdminManagementRepository {
  Stream<List<RiderProfile>> watchRiders();

  Stream<List<AppUser>> watchCustomers();

  Future<void> approveRider({required String riderId, required String adminId});

  Future<void> suspendRider({required String riderId, required String adminId});

  Future<void> setRiderAvailability({
    required String riderId,
    required bool isAvailable,
  });
}
