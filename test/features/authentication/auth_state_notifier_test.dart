import 'package:deliverzler/core/exceptions/app_exceptions.dart';
import 'package:deliverzler/features/authentication/domain/entities/app_user.dart';
import 'package:deliverzler/features/authentication/domain/entities/auth_state.dart';
import 'package:deliverzler/features/authentication/domain/repositories/auth_repository.dart';
import 'package:deliverzler/features/authentication/presentation/providers/auth_providers.dart';
import 'package:deliverzler/features/authentication/presentation/providers/auth_state_provider.dart';
import 'package:deliverzler/shared/models/user_role.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockRepo;

  setUp(() {
    mockRepo = MockAuthRepository();
    when(
      () => mockRepo.authStateChanges(),
    ).thenAnswer((_) => const Stream<AppUser?>.empty());
  });

  test(
    'AuthStateNotifier transitions to authenticated on signInWithEmail',
    () async {
      const expectedUser = AppUser(
        uid: 'u1',
        fullName: 'Alex',
        email: 'alex@example.com',
        phoneNumber: '+1555',
        role: UserRole.customer,
        accountStatus: AccountStatus.active,
      );
      when(
        () => mockRepo.signInWithEmailAndPassword(
          email: 'alex@example.com',
          password: 'password123',
        ),
      ).thenAnswer((_) async => expectedUser);

      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(mockRepo)],
      );
      addTearDown(container.dispose);

      final failure = await container
          .read(authStateProvider.notifier)
          .signInWithEmail(email: 'alex@example.com', password: 'password123');

      expect(failure, isNull);
      final state = container.read(authStateProvider);
      expect(state.status, AuthStatus.authenticated);
      expect(state.user?.uid, 'u1');
    },
  );

  test(
    'AuthStateNotifier sets errorMessage when signInWithEmail fails',
    () async {
      when(
        () => mockRepo.signInWithEmailAndPassword(
          email: 'alex@example.com',
          password: 'wrong',
        ),
      ).thenThrow(const AuthException('Incorrect email or password.'));

      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(mockRepo)],
      );
      addTearDown(container.dispose);

      final failure = await container
          .read(authStateProvider.notifier)
          .signInWithEmail(email: 'alex@example.com', password: 'wrong');

      expect(failure, isNotNull);
      final state = container.read(authStateProvider);
      expect(state.status, AuthStatus.unauthenticated);
      expect(state.errorMessage, 'Incorrect email or password.');
    },
  );
}
