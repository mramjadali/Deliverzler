import 'package:deliverzler/shared/models/user_role.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tracks the currently previewed [UserRole] during Phase 3 UI development.
///
/// In Phase 4+, this will be derived from the authenticated user's profile.
class ActiveRoleNotifier extends Notifier<UserRole> {
  @override
  UserRole build() => UserRole.customer;

  void setRole(UserRole role) => state = role;
}

final activeRoleProvider = NotifierProvider<ActiveRoleNotifier, UserRole>(
  ActiveRoleNotifier.new,
);
