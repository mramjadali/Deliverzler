import 'package:deliverzler/shared/models/user_role.dart';

/// Account lifecycle status stored in Firestore `users/{uid}`.
enum AccountStatus {
  active,
  pendingApproval,
  suspended,
  disabled;

  static AccountStatus fromString(String? value) {
    return switch (value) {
      'active' => AccountStatus.active,
      'pendingApproval' || 'pending_approval' => AccountStatus.pendingApproval,
      'suspended' => AccountStatus.suspended,
      'disabled' => AccountStatus.disabled,
      _ => AccountStatus.active,
    };
  }

  String toFirestoreValue() {
    return switch (this) {
      AccountStatus.active => 'active',
      AccountStatus.pendingApproval => 'pendingApproval',
      AccountStatus.suspended => 'suspended',
      AccountStatus.disabled => 'disabled',
    };
  }
}

/// Core authenticated user domain entity.
class AppUser {
  const AppUser({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.role,
    required this.accountStatus,
    this.profileImageUrl,
    this.createdAt,
    this.updatedAt,
  });

  final String uid;
  final String fullName;
  final String email;
  final String phoneNumber;
  final UserRole role;
  final AccountStatus accountStatus;
  final String? profileImageUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isActive => accountStatus == AccountStatus.active;
  bool get isPendingRider =>
      role == UserRole.rider && accountStatus == AccountStatus.pendingApproval;
  bool get isApprovedRider => role == UserRole.rider && isActive;
  bool get isAdmin => role == UserRole.admin && isActive;

  AppUser copyWith({
    String? fullName,
    String? phoneNumber,
    String? profileImageUrl,
    DateTime? updatedAt,
  }) {
    return AppUser(
      uid: uid,
      fullName: fullName ?? this.fullName,
      email: email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      role: role,
      accountStatus: accountStatus,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
