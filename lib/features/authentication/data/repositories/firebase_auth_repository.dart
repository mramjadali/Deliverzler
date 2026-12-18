import 'package:deliverzler/core/exceptions/app_exceptions.dart';
import 'package:deliverzler/core/logger/app_logger.dart';
import 'package:deliverzler/features/authentication/data/datasources/firebase_auth_datasource.dart';
import 'package:deliverzler/features/authentication/data/datasources/firestore_user_datasource.dart';
import 'package:deliverzler/features/authentication/data/models/user_model.dart';
import 'package:deliverzler/features/authentication/domain/entities/app_user.dart';
import 'package:deliverzler/features/authentication/domain/repositories/auth_repository.dart';
import 'package:deliverzler/shared/models/user_role.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Production [AuthRepository] backed by Firebase Auth and Cloud Firestore.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._authDataSource, this._userDataSource);

  final FirebaseAuthDataSource _authDataSource;
  final FirestoreUserDataSource _userDataSource;

  @override
  Stream<AppUser?> authStateChanges() {
    return _authDataSource.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) return null;
      try {
        final profile = await _userDataSource.getUser(firebaseUser.uid);
        if (profile == null) return null;
        return await _enforceTrustedRole(firebaseUser, profile);
      } catch (e, st) {
        AppLogger.error(
          'Failed to resolve authenticated user profile',
          error: e,
          stackTrace: st,
        );
        return null;
      }
    });
  }

  @override
  Future<AppUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final credential = await _authDataSource.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final firebaseUser = credential.user;
    if (firebaseUser == null) {
      throw const AuthException(
        'Sign-in failed. Please try again.',
        code: 'null-user',
      );
    }

    final profile = await _userDataSource.getUser(firebaseUser.uid);
    if (profile == null) {
      throw const AuthException(
        'Your user profile is missing. Please contact support.',
        code: 'missing-profile',
      );
    }
    if (profile.accountStatus == AccountStatus.disabled ||
        profile.accountStatus == AccountStatus.suspended) {
      await _authDataSource.signOut();
      throw const AuthException(
        'Your account is currently disabled or suspended.',
        code: 'account-disabled',
      );
    }

    return _enforceTrustedRole(firebaseUser, profile);
  }

  @override
  Future<AppUser> registerWithEmailAndPassword({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    bool registerAsRider = false,
  }) async {
    final credential = await _authDataSource.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final firebaseUser = credential.user;
    if (firebaseUser == null) {
      throw const AuthException(
        'Registration failed. Please try again.',
        code: 'null-user',
      );
    }

    // Public registration can only create Customer (active) or Rider
    // (pendingApproval). Admin accounts are never created publicly.
    final userModel = UserModel(
      uid: firebaseUser.uid,
      fullName: fullName,
      email: email,
      phoneNumber: phoneNumber,
      role: registerAsRider ? UserRole.rider : UserRole.customer,
      accountStatus: registerAsRider
          ? AccountStatus.pendingApproval
          : AccountStatus.active,
    );

    await _userDataSource.createUser(userModel);
    return userModel;
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    final credential = await _authDataSource.signInWithGoogle();
    final firebaseUser = credential.user;
    if (firebaseUser == null) {
      throw const AuthException(
        'Google Sign-In failed. Please try again.',
        code: 'null-user',
      );
    }

    final existing = await _userDataSource.getUser(firebaseUser.uid);
    if (existing != null) {
      if (existing.accountStatus == AccountStatus.disabled ||
          existing.accountStatus == AccountStatus.suspended) {
        await _authDataSource.signOut();
        throw const AuthException(
          'Your account is currently disabled or suspended.',
          code: 'account-disabled',
        );
      }
      return _enforceTrustedRole(firebaseUser, existing);
    }

    // First-time Google Sign-In creates a standard Customer profile by default.
    final newUser = UserModel(
      uid: firebaseUser.uid,
      fullName: firebaseUser.displayName ?? 'Deliverzler User',
      email: firebaseUser.email ?? '',
      phoneNumber: firebaseUser.phoneNumber ?? '',
      role: UserRole.customer,
      accountStatus: AccountStatus.active,
      profileImageUrl: firebaseUser.photoURL,
    );
    await _userDataSource.createUser(newUser);
    return newUser;
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) {
    return _authDataSource.sendPasswordResetEmail(email: email);
  }

  @override
  Future<void> signOut() => _authDataSource.signOut();

  @override
  Future<AppUser> updateProfile({
    required String uid,
    required String fullName,
    required String phoneNumber,
  }) {
    return _userDataSource.updateProfile(
      uid: uid,
      fullName: fullName,
      phoneNumber: phoneNumber,
    );
  }

  /// Ensures Admin access requires a trusted server-side Firebase ID-token
  /// claim, never trusting a Firestore field alone if tampered.
  Future<AppUser> _enforceTrustedRole(
    User firebaseUser,
    UserModel profile,
  ) async {
    if (profile.role == UserRole.admin) {
      final hasClaim = await _authDataSource.hasAdminClaim(firebaseUser);
      if (!hasClaim) {
        AppLogger.warning(
          'User ${profile.uid} has admin role in profile without trusted token claim. Downgrading session access.',
        );
        return UserModel(
          uid: profile.uid,
          fullName: profile.fullName,
          email: profile.email,
          phoneNumber: profile.phoneNumber,
          role: UserRole.customer,
          accountStatus: profile.accountStatus,
          profileImageUrl: profile.profileImageUrl,
          createdAt: profile.createdAt,
          updatedAt: profile.updatedAt,
        );
      }
    }
    return profile;
  }
}
