import 'package:deliverzler/core/router/app_router.dart';
import 'package:deliverzler/core/router/route_paths.dart';
import 'package:deliverzler/features/authentication/domain/entities/app_user.dart';
import 'package:deliverzler/features/authentication/domain/entities/auth_state.dart';
import 'package:deliverzler/shared/models/user_role.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('resolveAuthRedirect', () {
    test('redirects unauthenticated users from protected routes to /login', () {
      const state = AuthState.unauthenticated();
      expect(resolveAuthRedirect(state, RoutePaths.home), RoutePaths.login);
      expect(
        resolveAuthRedirect(state, RoutePaths.riderDashboard),
        RoutePaths.login,
      );
      expect(resolveAuthRedirect(state, RoutePaths.admin), RoutePaths.login);
      expect(resolveAuthRedirect(state, RoutePaths.login), isNull);
    });

    test('blocks customer from rider and admin routes', () {
      const state = AuthState.authenticated(
        user: AppUser(
          uid: 'c1',
          fullName: 'Customer',
          email: 'c@example.com',
          phoneNumber: '',
          role: UserRole.customer,
          accountStatus: AccountStatus.active,
        ),
      );

      expect(resolveAuthRedirect(state, RoutePaths.home), isNull);
      expect(
        resolveAuthRedirect(state, RoutePaths.riderDashboard),
        RoutePaths.home,
      );
      expect(resolveAuthRedirect(state, RoutePaths.admin), RoutePaths.home);
      expect(resolveAuthRedirect(state, RoutePaths.login), RoutePaths.home);
    });

    test('restricts pending rider to pending-approval screen', () {
      const state = AuthState.authenticated(
        user: AppUser(
          uid: 'r1',
          fullName: 'Pending Rider',
          email: 'r@example.com',
          phoneNumber: '',
          role: UserRole.rider,
          accountStatus: AccountStatus.pendingApproval,
        ),
      );

      expect(
        resolveAuthRedirect(state, RoutePaths.riderPendingApproval),
        isNull,
      );
      expect(
        resolveAuthRedirect(state, RoutePaths.riderDashboard),
        RoutePaths.riderPendingApproval,
      );
      expect(
        resolveAuthRedirect(state, RoutePaths.home),
        RoutePaths.riderPendingApproval,
      );
    });

    test('allows approved rider on rider routes and blocks admin/customer', () {
      const state = AuthState.authenticated(
        user: AppUser(
          uid: 'r2',
          fullName: 'Approved Rider',
          email: 'r2@example.com',
          phoneNumber: '',
          role: UserRole.rider,
          accountStatus: AccountStatus.active,
        ),
      );

      expect(resolveAuthRedirect(state, RoutePaths.riderDashboard), isNull);
      expect(
        resolveAuthRedirect(state, RoutePaths.admin),
        RoutePaths.riderDashboard,
      );
      expect(
        resolveAuthRedirect(state, RoutePaths.home),
        RoutePaths.riderDashboard,
      );
    });

    test('allows admin on admin routes and redirects away from login', () {
      const state = AuthState.authenticated(
        user: AppUser(
          uid: 'a1',
          fullName: 'Admin',
          email: 'a@example.com',
          phoneNumber: '',
          role: UserRole.admin,
          accountStatus: AccountStatus.active,
        ),
      );

      expect(resolveAuthRedirect(state, RoutePaths.admin), isNull);
      expect(resolveAuthRedirect(state, RoutePaths.login), RoutePaths.admin);
      expect(resolveAuthRedirect(state, RoutePaths.home), RoutePaths.admin);
    });
  });
}
