import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:deliverzler/features/authentication/data/datasources/firebase_auth_datasource.dart';
import 'package:deliverzler/features/authentication/data/datasources/firestore_user_datasource.dart';
import 'package:deliverzler/features/authentication/data/repositories/firebase_auth_repository.dart';
import 'package:deliverzler/features/authentication/domain/repositories/auth_repository.dart';
import 'package:deliverzler/features/authentication/domain/usecases/auth_usecases.dart';
import 'package:deliverzler/shared/providers/app_config_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

final firebaseFirestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final googleSignInProvider = Provider<GoogleSignIn>((ref) {
  return GoogleSignIn.instance;
});

/// Provides [AuthRepository] when Firebase is configured, or `null` otherwise.
final authRepositoryProvider = Provider<AuthRepository?>((ref) {
  final config = ref.watch(appConfigProvider);
  if (!config.isFirebaseConfigured) {
    return null;
  }

  final authDataSource = FirebaseAuthDataSource(
    ref.watch(firebaseAuthProvider),
    ref.watch(googleSignInProvider),
  );
  final userDataSource = FirestoreUserDataSource(
    ref.watch(firebaseFirestoreProvider),
  );

  return FirebaseAuthRepository(authDataSource, userDataSource);
});

final signInWithEmailUseCaseProvider = Provider<SignInWithEmailUseCase?>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return repo == null ? null : SignInWithEmailUseCase(repo);
});

final registerUserUseCaseProvider = Provider<RegisterUserUseCase?>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return repo == null ? null : RegisterUserUseCase(repo);
});

final signInWithGoogleUseCaseProvider = Provider<SignInWithGoogleUseCase?>((
  ref,
) {
  final repo = ref.watch(authRepositoryProvider);
  return repo == null ? null : SignInWithGoogleUseCase(repo);
});

final sendPasswordResetUseCaseProvider = Provider<SendPasswordResetUseCase?>((
  ref,
) {
  final repo = ref.watch(authRepositoryProvider);
  return repo == null ? null : SendPasswordResetUseCase(repo);
});

final signOutUseCaseProvider = Provider<SignOutUseCase?>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return repo == null ? null : SignOutUseCase(repo);
});

final updateUserProfileUseCaseProvider = Provider<UpdateUserProfileUseCase?>((
  ref,
) {
  final repo = ref.watch(authRepositoryProvider);
  return repo == null ? null : UpdateUserProfileUseCase(repo);
});
