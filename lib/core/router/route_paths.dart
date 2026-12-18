/// Centralized route paths for GoRouter navigation.
abstract final class RoutePaths {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';

  // Customer routes
  static const String home = '/home';
  static const String deliveries = '/deliveries';
  static const String createDelivery = '/deliveries/create';
  static const String tracking = '/tracking';
  static const String profile = '/profile';
  static const String editProfile = '/profile/edit';
  static const String savedAddresses = '/addresses';

  // Shared routes
  static const String notifications = '/notifications';
  static const String settings = '/settings';
  static const String support = '/support';

  // Rider routes
  static const String riderPendingApproval = '/rider/pending-approval';
  static const String riderDashboard = '/rider';
  static const String riderAssignments = '/rider/assignments';
  static const String riderPickupConfirmation = '/rider/pickup-confirmation';
  static const String riderActiveDelivery = '/rider/active-delivery';
  static const String riderNavigation = '/rider/navigation';
  static const String riderProofOfDelivery = '/rider/proof-of-delivery';
  static const String riderFailedDelivery = '/rider/failed-delivery';
  static const String riderHistory = '/rider/history';
  static const String riderProfile = '/rider/profile';

  // Admin routes
  static const String admin = '/admin';
  static const String adminOrders = '/admin/orders';
  static const String adminAssignRider = '/admin/assign-rider';
  static const String adminRiders = '/admin/riders';
  static const String adminRiderApproval = '/admin/riders/approvals';
  static const String adminCustomers = '/admin/customers';
  static const String adminPricing = '/admin/pricing';
  static const String adminPayments = '/admin/payments';
  static const String adminReports = '/admin/reports';
  static const String adminSettings = '/admin/settings';
}
