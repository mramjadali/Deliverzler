import 'package:deliverzler/core/router/route_names.dart';
import 'package:deliverzler/core/router/route_paths.dart';
import 'package:deliverzler/core/router/splash_screen.dart';
import 'package:deliverzler/core/router/unknown_route_screen.dart';
import 'package:deliverzler/features/admin/presentation/screens/admin_dashboard_screen.dart';
import 'package:deliverzler/features/admin/presentation/screens/admin_operations_screens.dart';
import 'package:deliverzler/features/admin/presentation/screens/admin_orders_screens.dart';
import 'package:deliverzler/features/admin/presentation/screens/admin_people_screens.dart';
import 'package:deliverzler/features/admin/presentation/screens/admin_shell_screen.dart';
import 'package:deliverzler/features/authentication/domain/entities/auth_state.dart';
import 'package:deliverzler/features/authentication/presentation/providers/auth_state_provider.dart';
import 'package:deliverzler/features/authentication/presentation/screens/forgot_password_screen.dart';
import 'package:deliverzler/features/authentication/presentation/screens/login_screen.dart';
import 'package:deliverzler/features/authentication/presentation/screens/onboarding_screen.dart';
import 'package:deliverzler/features/authentication/presentation/screens/register_screen.dart';
import 'package:deliverzler/features/authentication/presentation/screens/rider_pending_approval_screen.dart';
import 'package:deliverzler/features/delivery/presentation/screens/create_delivery_screen.dart';
import 'package:deliverzler/features/delivery/presentation/screens/order_details_screen.dart';
import 'package:deliverzler/features/delivery/presentation/screens/order_history_screen.dart';
import 'package:deliverzler/features/delivery/presentation/screens/rider_assignments_screen.dart';
import 'package:deliverzler/features/delivery/presentation/screens/rider_delivery_details_screen.dart';
import 'package:deliverzler/features/delivery/presentation/screens/rider_workflow_screens.dart';
import 'package:deliverzler/features/home/presentation/screens/customer_home_screen.dart';
import 'package:deliverzler/features/home/presentation/screens/customer_shell_screen.dart';
import 'package:deliverzler/features/home/presentation/screens/rider_dashboard_screen.dart';
import 'package:deliverzler/features/home/presentation/screens/rider_shell_screen.dart';
import 'package:deliverzler/features/location/presentation/screens/saved_addresses_screen.dart';
import 'package:deliverzler/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:deliverzler/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:deliverzler/features/profile/presentation/screens/profile_screen.dart';
import 'package:deliverzler/features/profile/presentation/screens/rider_profile_screen.dart';
import 'package:deliverzler/features/profile/presentation/screens/settings_screen.dart';
import 'package:deliverzler/features/profile/presentation/screens/support_screen.dart';
import 'package:deliverzler/features/tracking/presentation/screens/live_tracking_screen.dart';
import 'package:deliverzler/shared/models/user_role.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Notifies [GoRouter] when [authStateProvider] changes without recreating
/// the router instance.
class RouterRefreshNotifier extends ChangeNotifier {
  RouterRefreshNotifier(Ref ref) {
    _subscription = ref.listen<AuthState>(
      authStateProvider,
      (_, _) => notifyListeners(),
    );
  }

  late final ProviderSubscription<AuthState> _subscription;

  @override
  void dispose() {
    _subscription.close();
    super.dispose();
  }
}

/// Pure, testable redirect resolver enforcing authentication and role access.
String? resolveAuthRedirect(AuthState authState, String location) {
  // When Firebase is not configured (Phase 2–3 development preview), allow
  // unrestricted navigation across preview workspaces.
  if (authState.status == AuthStatus.unconfigured) {
    return null;
  }

  if (authState.status == AuthStatus.loading) {
    return null;
  }

  final isAuthRoute =
      location == RoutePaths.login ||
      location == RoutePaths.register ||
      location == RoutePaths.forgotPassword ||
      location == RoutePaths.onboarding ||
      location == RoutePaths.splash;

  if (!authState.isAuthenticated) {
    return isAuthRoute ? null : RoutePaths.login;
  }

  final isSharedRoute =
      location == RoutePaths.notifications ||
      location == RoutePaths.settings ||
      location == RoutePaths.support;

  // Pending riders can only access the pending-approval screen and support.
  if (authState.isPendingRider) {
    if (location == RoutePaths.riderPendingApproval ||
        location == RoutePaths.support) {
      return null;
    }
    return RoutePaths.riderPendingApproval;
  }

  final isRiderRoute =
      location.startsWith(RoutePaths.riderDashboard) &&
      location != RoutePaths.riderPendingApproval;
  final isAdminRoute = location.startsWith(RoutePaths.admin);
  final isCustomerRoute =
      location.startsWith(RoutePaths.home) ||
      location.startsWith(RoutePaths.deliveries) ||
      location.startsWith(RoutePaths.tracking) ||
      location.startsWith(RoutePaths.profile) ||
      location.startsWith(RoutePaths.savedAddresses);

  final role = authState.role;
  if (role == UserRole.admin && authState.isAdmin) {
    if (isAuthRoute ||
        location == RoutePaths.riderPendingApproval ||
        isRiderRoute ||
        isCustomerRoute) {
      return RoutePaths.admin;
    }
    return null;
  }

  if (role == UserRole.rider && authState.isApprovedRider) {
    if (isAuthRoute ||
        location == RoutePaths.riderPendingApproval ||
        isAdminRoute ||
        isCustomerRoute) {
      return RoutePaths.riderDashboard;
    }
    return null;
  }

  // Default: Customer role
  if (isAuthRoute ||
      location == RoutePaths.riderPendingApproval ||
      isRiderRoute ||
      isAdminRoute) {
    return RoutePaths.home;
  }

  if (isSharedRoute || isCustomerRoute) {
    return null;
  }

  return null;
}

/// Centralized [GoRouter] provider with role-specific navigation shells.
final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = RouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: RoutePaths.splash,
    debugLogDiagnostics: kDebugMode,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authStateProvider);
      return resolveAuthRedirect(authState, state.matchedLocation);
    },
    errorBuilder: (context, state) =>
        UnknownRouteScreen(location: state.uri.toString()),
    routes: [
      GoRoute(
        path: RoutePaths.splash,
        name: RouteNames.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: RoutePaths.onboarding,
        name: RouteNames.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: RoutePaths.login,
        name: RouteNames.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RoutePaths.register,
        name: RouteNames.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: RoutePaths.forgotPassword,
        name: RouteNames.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: RoutePaths.riderPendingApproval,
        name: RouteNames.riderPendingApproval,
        builder: (context, state) => const RiderPendingApprovalScreen(),
      ),

      // Customer Shell & nested routes
      ShellRoute(
        builder: (context, state, child) => CustomerShellScreen(child: child),
        routes: [
          GoRoute(
            path: RoutePaths.home,
            name: RouteNames.home,
            builder: (context, state) => const CustomerHomeScreen(),
          ),
          GoRoute(
            path: RoutePaths.deliveries,
            name: RouteNames.deliveries,
            builder: (context, state) => const OrderHistoryScreen(),
          ),
          GoRoute(
            path: RoutePaths.tracking,
            name: RouteNames.tracking,
            builder: (context, state) => const LiveTrackingScreen(),
          ),
          GoRoute(
            path: RoutePaths.profile,
            name: RouteNames.profile,
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: RoutePaths.createDelivery,
        name: RouteNames.createDelivery,
        builder: (context, state) => const CreateDeliveryScreen(),
      ),
      GoRoute(
        path: '${RoutePaths.deliveries}/:orderId',
        name: RouteNames.orderDetails,
        builder: (context, state) =>
            OrderDetailsScreen(orderId: state.pathParameters['orderId'] ?? ''),
      ),
      GoRoute(
        path: RoutePaths.editProfile,
        name: RouteNames.editProfile,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: RoutePaths.savedAddresses,
        name: RouteNames.savedAddresses,
        builder: (context, state) => const SavedAddressesScreen(),
      ),

      // Shared routes
      GoRoute(
        path: RoutePaths.notifications,
        name: RouteNames.notifications,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: RoutePaths.settings,
        name: RouteNames.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: RoutePaths.support,
        name: RouteNames.support,
        builder: (context, state) => const SupportScreen(),
      ),

      // Rider Shell & workflow routes
      ShellRoute(
        builder: (context, state, child) => RiderShellScreen(child: child),
        routes: [
          GoRoute(
            path: RoutePaths.riderDashboard,
            name: RouteNames.riderDashboard,
            builder: (context, state) => const RiderDashboardScreen(),
          ),
          GoRoute(
            path: RoutePaths.riderAssignments,
            name: RouteNames.riderAssignments,
            builder: (context, state) => const RiderAssignmentsScreen(),
          ),
          GoRoute(
            path: RoutePaths.riderHistory,
            name: RouteNames.riderHistory,
            builder: (context, state) => const RiderDeliveryHistoryScreen(),
          ),
          GoRoute(
            path: RoutePaths.riderProfile,
            name: RouteNames.riderProfile,
            builder: (context, state) => const RiderProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '${RoutePaths.riderAssignments}/:orderId',
        name: RouteNames.riderDeliveryDetails,
        builder: (context, state) => RiderDeliveryDetailsScreen(
          orderId: state.pathParameters['orderId'] ?? '',
        ),
      ),
      GoRoute(
        path: RoutePaths.riderPickupConfirmation,
        name: RouteNames.riderPickupConfirmation,
        builder: (context, state) => const PickupConfirmationScreen(),
      ),
      GoRoute(
        path: RoutePaths.riderActiveDelivery,
        name: RouteNames.riderActiveDelivery,
        builder: (context, state) => const ActiveDeliveryScreen(),
      ),
      GoRoute(
        path: RoutePaths.riderNavigation,
        name: RouteNames.riderNavigation,
        builder: (context, state) => const RiderNavigationScreen(),
      ),
      GoRoute(
        path: RoutePaths.riderProofOfDelivery,
        name: RouteNames.riderProofOfDelivery,
        builder: (context, state) => const ProofOfDeliveryScreen(),
      ),
      GoRoute(
        path: RoutePaths.riderFailedDelivery,
        name: RouteNames.riderFailedDelivery,
        builder: (context, state) => const FailedDeliveryScreen(),
      ),

      // Admin Shell & operations routes
      ShellRoute(
        builder: (context, state, child) => AdminShellScreen(child: child),
        routes: [
          GoRoute(
            path: RoutePaths.admin,
            name: RouteNames.admin,
            builder: (context, state) => const AdminDashboardScreen(),
          ),
          GoRoute(
            path: RoutePaths.adminOrders,
            name: RouteNames.adminOrders,
            builder: (context, state) => const AdminOrdersScreen(),
          ),
          GoRoute(
            path: RoutePaths.adminRiders,
            name: RouteNames.adminRiders,
            builder: (context, state) => const RiderManagementScreen(),
          ),
          GoRoute(
            path: RoutePaths.adminSettings,
            name: RouteNames.adminSettings,
            builder: (context, state) => const AdminSettingsScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '${RoutePaths.adminOrders}/:orderId',
        name: RouteNames.adminOrderDetails,
        builder: (context, state) => AdminOrderDetailsScreen(
          orderId: state.pathParameters['orderId'] ?? '',
        ),
      ),
      GoRoute(
        path: '${RoutePaths.adminAssignRider}/:orderId',
        name: RouteNames.adminAssignRider,
        builder: (context, state) => DeliveryAssignmentScreen(
          orderId: state.pathParameters['orderId'] ?? '',
        ),
      ),
      GoRoute(
        path: RoutePaths.adminRiderApproval,
        name: RouteNames.adminRiderApproval,
        builder: (context, state) => const RiderApprovalScreen(),
      ),
      GoRoute(
        path: RoutePaths.adminCustomers,
        name: RouteNames.adminCustomers,
        builder: (context, state) => const CustomerManagementScreen(),
      ),
      GoRoute(
        path: RoutePaths.adminPricing,
        name: RouteNames.adminPricing,
        builder: (context, state) => const PricingConfigScreen(),
      ),
      GoRoute(
        path: RoutePaths.adminPayments,
        name: RouteNames.adminPayments,
        builder: (context, state) => const PaymentMonitoringScreen(),
      ),
      GoRoute(
        path: RoutePaths.adminReports,
        name: RouteNames.adminReports,
        builder: (context, state) => const AdminReportsScreen(),
      ),
    ],
  );
});
