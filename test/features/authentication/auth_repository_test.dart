import 'package:deliverzler/core/exceptions/app_exceptions.dart';
import 'package:deliverzler/features/authentication/data/datasources/firebase_auth_datasource.dart';
import 'package:deliverzler/features/authentication/data/datasources/firestore_user_datasource.dart';
import 'package:deliverzler/features/authentication/data/models/user_model.dart';
import 'package:deliverzler/features/authentication/data/repositories/firebase_auth_repository.dart';
import 'package:deliverzler/features/authentication/domain/entities/app_user.dart';
import 'package:deliverzler/shared/models/user_role.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFirebaseAuthDataSource extends Mock
    implements FirebaseAuthDataSource {}

class MockFirestoreUserDataSource extends Mock
    implements FirestoreUserDataSource {}

class MockUserCredential extends Mock implements UserCredential {}

class MockFirebaseUser extends Mock implements User {}

void main() {
  late MockFirebaseAuthDataSource authDataSource;
  late MockFirestoreUserDataSource userDataSource;
  late FirebaseAuthRepository repository;
  late MockUserCredential credential;
  late MockFirebaseUser firebaseUser;

  setUpAll(() {
    registerFallbackValue(
      const UserModel(
        uid: 'fallback',
        fullName: '',
        email: '',
        phoneNumber: '',
        role: UserRole.customer,
        accountStatus: AccountStatus.active,
      ),
    );
  });

  setUp(() {
    authDataSource = MockFirebaseAuthDataSource();
    userDataSource = MockFirestoreUserDataSource();
    repository = FirebaseAuthRepository(authDataSource, userDataSource);
    credential = MockUserCredential();
    firebaseUser = MockFirebaseUser();
    when(() => credential.user).thenReturn(firebaseUser);
    when(() => firebaseUser.uid).thenReturn('uid-123');
    when(() => firebaseUser.displayName).thenReturn('Alex Morgan');
    when(() => firebaseUser.email).thenReturn('alex@example.com');
    when(() => firebaseUser.phoneNumber).thenReturn(null);
    when(() => firebaseUser.photoURL).thenReturn(null);
  });

  group('FirebaseAuthRepository', () {
    test(
      'signInWithEmailAndPassword returns active customer profile',
      () async {
        when(
          () => authDataSource.signInWithEmailAndPassword(
            email: 'alex@example.com',
            password: 'password123',
          ),
        ).thenAnswer((_) async => credential);

        when(() => userDataSource.getUser('uid-123')).thenAnswer(
          (_) async => const UserModel(
            uid: 'uid-123',
            fullName: 'Alex Morgan',
            email: 'alex@example.com',
            phoneNumber: '+1555',
            role: UserRole.customer,
            accountStatus: AccountStatus.active,
          ),
        );

        final user = await repository.signInWithEmailAndPassword(
          email: 'alex@example.com',
          password: 'password123',
        );

        expect(user.uid, 'uid-123');
        expect(user.role, UserRole.customer);
      },
    );

    test(
      'signInWithEmailAndPassword throws when Firestore profile is missing',
      () async {
        when(
          () => authDataSource.signInWithEmailAndPassword(
            email: 'alex@example.com',
            password: 'password123',
          ),
        ).thenAnswer((_) async => credential);
        when(
          () => userDataSource.getUser('uid-123'),
        ).thenAnswer((_) async => null);

        await expectLater(
          repository.signInWithEmailAndPassword(
            email: 'alex@example.com',
            password: 'password123',
          ),
          throwsA(isA<AuthException>()),
        );
      },
    );

    test(
      'registerWithEmailAndPassword creates pending rider when requested',
      () async {
        when(
          () => authDataSource.createUserWithEmailAndPassword(
            email: 'rider@example.com',
            password: 'password123',
          ),
        ).thenAnswer((_) async => credential);
        when(() => userDataSource.createUser(any())).thenAnswer((_) async {});

        final user = await repository.registerWithEmailAndPassword(
          fullName: 'Jordan Blake',
          email: 'rider@example.com',
          phoneNumber: '+15550000',
          password: 'password123',
          registerAsRider: true,
        );

        expect(user.role, UserRole.rider);
        expect(user.accountStatus, AccountStatus.pendingApproval);
        expect(user.isPendingRider, isTrue);
      },
    );

    test(
      'downgrades admin role if ID-token lacks trusted admin claim',
      () async {
        when(
          () => authDataSource.signInWithEmailAndPassword(
            email: 'admin@example.com',
            password: 'password123',
          ),
        ).thenAnswer((_) async => credential);
        when(() => userDataSource.getUser('uid-123')).thenAnswer(
          (_) async => const UserModel(
            uid: 'uid-123',
            fullName: 'Fake Admin',
            email: 'admin@example.com',
            phoneNumber: '',
            role: UserRole.admin,
            accountStatus: AccountStatus.active,
          ),
        );
        when(
          () => authDataSource.hasAdminClaim(firebaseUser),
        ).thenAnswer((_) async => false);

        final user = await repository.signInWithEmailAndPassword(
          email: 'admin@example.com',
          password: 'password123',
        );

        expect(user.role, UserRole.customer);
        expect(user.isAdmin, isFalse);
      },
    );

    test(
      'signInWithGoogle creates customer profile on first sign-in',
      () async {
        when(
          () => authDataSource.signInWithGoogle(),
        ).thenAnswer((_) async => credential);
        when(
          () => userDataSource.getUser('uid-123'),
        ).thenAnswer((_) async => null);
        when(() => userDataSource.createUser(any())).thenAnswer((_) async {});

        final user = await repository.signInWithGoogle();
        expect(user.role, UserRole.customer);
        expect(user.accountStatus, AccountStatus.active);
        verify(() => userDataSource.createUser(any())).called(1);
      },
    );
  });
}
