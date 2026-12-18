/// Centralized route names for GoRouter navigation.
abstract final class RouteNames {
  static const String splash = 'splash';
  static const String onboarding = 'onboarding';
  static const String login = 'login';
  static const String register = 'register';
  static const String forgotPassword = 'forgotPassword';

  // Customer routes
  static const String home = 'home';
  static const String deliveries = 'deliveries';
  static const String orderDetails = 'orderDetails';
  static const String createDelivery = 'createDelivery';
  static const String tracking = 'tracking';
  static const String profile = 'profile';
  static const String editProfile = 'editProfile';
  static const String savedAddresses = 'savedAddresses';

  // Shared routes
  static const String notifications = 'notifications';
  static const String settings = 'settings';
  static const String support = 'support';

  // Rider routes
  static const String riderPendingApproval = 'riderPendingApproval';
  static const String riderDashboard = 'riderDashboard';
  static const String riderAssignments = 'riderAssignments';
  static const String riderDeliveryDetails = 'riderDeliveryDetails';
  static const String riderPickupConfirmation = 'riderPickupConfirmation';
  static const String riderActiveDelivery = 'riderActiveDelivery';
  static const String riderNavigation = 'riderNavigation';
  static const String riderProofOfDelivery = 'riderProofOfDelivery';
  static const String riderFailedDelivery = 'riderFailedDelivery';
  static const String riderHistory = 'riderHistory';
  static const String riderProfile = 'riderProfile';

  // Admin routes
  static const String admin = 'admin';
  static const String adminOrders = 'adminOrders';
  static const String adminOrderDetails = 'adminOrderDetails';
  static const String adminAssignRider = 'adminAssignRider';
  static const String adminRiders = 'adminRiders';
  static const String adminRiderApproval = 'adminRiderApproval';
  static const String adminCustomers = 'adminCustomers';
  static const String adminPricing = 'adminPricing';
  static const String adminPayments = 'adminPayments';
  static const String adminReports = 'adminReports';
  static const String adminSettings = 'adminSettings';
}
