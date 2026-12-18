import 'package:deliverzler/features/admin/data/repositories/firestore_admin_management_repository.dart';
import 'package:deliverzler/features/admin/domain/entities/rider_profile.dart';
import 'package:deliverzler/features/authentication/domain/entities/app_user.dart';
import 'package:deliverzler/features/authentication/presentation/providers/auth_providers.dart';
import 'package:deliverzler/features/authentication/presentation/providers/auth_state_provider.dart';
import 'package:deliverzler/features/delivery/data/repositories/firestore_delivery_repository.dart';
import 'package:deliverzler/features/delivery/domain/entities/delivery_order.dart';
import 'package:deliverzler/features/delivery/domain/entities/delivery_pricing.dart';
import 'package:deliverzler/features/delivery/domain/repositories/delivery_repository.dart';
import 'package:deliverzler/features/location/data/repositories/firestore_saved_address_repository.dart';
import 'package:deliverzler/features/location/domain/entities/saved_address.dart';
import 'package:deliverzler/shared/providers/app_config_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final deliveryRepositoryProvider = Provider<DeliveryRepository?>((ref) {
  final config = ref.watch(appConfigProvider);
  if (!config.isFirebaseConfigured) return null;
  return FirestoreDeliveryRepository(ref.watch(firebaseFirestoreProvider));
});

final savedAddressRepositoryProvider = Provider<SavedAddressRepository?>((ref) {
  final config = ref.watch(appConfigProvider);
  if (!config.isFirebaseConfigured) return null;
  return FirestoreSavedAddressRepository(ref.watch(firebaseFirestoreProvider));
});

final adminManagementRepositoryProvider = Provider<AdminManagementRepository?>((
  ref,
) {
  final config = ref.watch(appConfigProvider);
  if (!config.isFirebaseConfigured) return null;
  return FirestoreAdminManagementRepository(
    ref.watch(firebaseFirestoreProvider),
  );
});

final pricingConfigProvider = FutureProvider<DeliveryPricingConfig>((
  ref,
) async {
  final repo = ref.watch(deliveryRepositoryProvider);
  if (repo == null) return const DeliveryPricingConfig();
  return repo.getPricingConfig();
});

final customerOrdersProvider = StreamProvider<List<DeliveryOrder>>((ref) {
  final repo = ref.watch(deliveryRepositoryProvider);
  final userId = ref.watch(authStateProvider).user?.uid;
  if (repo == null || userId == null) {
    return const Stream.empty();
  }
  return repo.watchCustomerOrders(userId);
});

final riderAssignmentsProvider = StreamProvider<List<DeliveryOrder>>((ref) {
  final repo = ref.watch(deliveryRepositoryProvider);
  final userId = ref.watch(authStateProvider).user?.uid;
  if (repo == null || userId == null) {
    return const Stream.empty();
  }
  return repo.watchRiderAssignments(userId);
});

final savedAddressesProvider = StreamProvider<List<SavedAddress>>((ref) {
  final repo = ref.watch(savedAddressRepositoryProvider);
  final userId = ref.watch(authStateProvider).user?.uid;
  if (repo == null || userId == null) {
    return const Stream.empty();
  }
  return repo.watchAddresses(userId);
});

final adminRidersProvider = StreamProvider<List<RiderProfile>>((ref) {
  final repo = ref.watch(adminManagementRepositoryProvider);
  if (repo == null) return const Stream.empty();
  return repo.watchRiders();
});

final adminCustomersProvider = StreamProvider<List<AppUser>>((ref) {
  final repo = ref.watch(adminManagementRepositoryProvider);
  if (repo == null) return const Stream.empty();
  return repo.watchCustomers();
});
