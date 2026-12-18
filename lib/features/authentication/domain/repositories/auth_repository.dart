import 'package:deliverzler/features/authentication/domain/entities/app_user.dart';

/// Domain contract for authentication and user profile operations.
abstract interface class AuthRepository {
  Stream<AppUser?> authStateChanges();

  Future<AppUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  /// Registers a Customer or Rider account.
  ///
  /// Public registration never creates Admin accounts.
  /// Rider registrations start with [AccountStatus.pendingApproval].
  Future<AppUser> registerWithEmailAndPassword({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    bool registerAsRider = false,
  });

  Future<AppUser> signInWithGoogle();

  Future<void> sendPasswordResetEmail({required String email});

  Future<void> signOut();

  /// Updates permitted personal fields only (never role or accountStatus).
  Future<AppUser> updateProfile({
    required String uid,
    required String fullName,
    required String phoneNumber,
  });
}
