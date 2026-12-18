import 'package:deliverzler/features/authentication/domain/entities/app_user.dart';
import 'package:deliverzler/shared/models/user_role.dart';

/// Represents the current authentication status.
enum AuthStatus { unconfigured, loading, unauthenticated, authenticated }

/// Immutable authentication state exposed to presentation and routing.
class AuthState {
  const AuthState({required this.status, this.user, this.errorMessage});

  const AuthState.unconfigured()
    : status = AuthStatus.unconfigured,
      user = null,
      errorMessage = null;

  const AuthState.loading()
    : status = AuthStatus.loading,
      user = null,
      errorMessage = null;

  const AuthState.unauthenticated({this.errorMessage})
    : status = AuthStatus.unauthenticated,
      user = null;

  const AuthState.authenticated({required AppUser this.user})
    : status = AuthStatus.authenticated,
      errorMessage = null;

  final AuthStatus status;
  final AppUser? user;
  final String? errorMessage;

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && user != null;

  UserRole? get role => user?.role;
  bool get isPendingRider => user?.isPendingRider ?? false;
  bool get isApprovedRider => user?.isApprovedRider ?? false;
  bool get isAdmin => user?.isAdmin ?? false;
}
