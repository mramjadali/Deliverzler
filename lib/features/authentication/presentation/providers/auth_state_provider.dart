import 'dart:async';

import 'package:deliverzler/core/errors/error_mapper.dart';
import 'package:deliverzler/core/errors/failures.dart';
import 'package:deliverzler/features/authentication/domain/entities/app_user.dart';
import 'package:deliverzler/features/authentication/domain/entities/auth_state.dart';
import 'package:deliverzler/features/authentication/presentation/providers/auth_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Manages authentication state and delegates auth actions to domain use cases.
class AuthStateNotifier extends Notifier<AuthState> {
  StreamSubscription<AppUser?>? _authSubscription;

  @override
  AuthState build() {
    final repo = ref.watch(authRepositoryProvider);
    if (repo == null) {
      return const AuthState.unconfigured();
    }

    _authSubscription?.cancel();
    _authSubscription = repo.authStateChanges().listen(
      (user) {
        if (user == null) {
          state = const AuthState.unauthenticated();
        } else {
          state = AuthState.authenticated(user: user);
        }
      },
      onError: (Object error) {
        final failure = ErrorMapper.mapException(error);
        state = AuthState.unauthenticated(errorMessage: failure.message);
      },
    );

    ref.onDispose(() {
      _authSubscription?.cancel();
    });

    return const AuthState.loading();
  }

  Future<Failure?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final useCase = ref.read(signInWithEmailUseCaseProvider);
    if (useCase == null) {
      return const ConfigurationFailure(
        'Firebase is not configured. See FIREBASE_SETUP.md.',
      );
    }

    state = const AuthState.loading();
    try {
      final user = await useCase(email: email, password: password);
      state = AuthState.authenticated(user: user);
      return null;
    } catch (e) {
      final failure = ErrorMapper.mapException(e);
      state = AuthState.unauthenticated(errorMessage: failure.message);
      return failure;
    }
  }

  Future<Failure?> register({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    bool registerAsRider = false,
  }) async {
    final useCase = ref.read(registerUserUseCaseProvider);
    if (useCase == null) {
      return const ConfigurationFailure(
        'Firebase is not configured. See FIREBASE_SETUP.md.',
      );
    }

    state = const AuthState.loading();
    try {
      final user = await useCase(
        fullName: fullName,
        email: email,
        phoneNumber: phoneNumber,
        password: password,
        registerAsRider: registerAsRider,
      );
      state = AuthState.authenticated(user: user);
      return null;
    } catch (e) {
      final failure = ErrorMapper.mapException(e);
      state = AuthState.unauthenticated(errorMessage: failure.message);
      return failure;
    }
  }

  Future<Failure?> signInWithGoogle() async {
    final useCase = ref.read(signInWithGoogleUseCaseProvider);
    if (useCase == null) {
      return const ConfigurationFailure(
        'Firebase is not configured. See FIREBASE_SETUP.md.',
      );
    }

    state = const AuthState.loading();
    try {
      final user = await useCase();
      state = AuthState.authenticated(user: user);
      return null;
    } catch (e) {
      final failure = ErrorMapper.mapException(e);
      state = AuthState.unauthenticated(errorMessage: failure.message);
      return failure;
    }
  }

  Future<Failure?> sendPasswordReset({required String email}) async {
    final useCase = ref.read(sendPasswordResetUseCaseProvider);
    if (useCase == null) {
      return const ConfigurationFailure(
        'Firebase is not configured. See FIREBASE_SETUP.md.',
      );
    }

    try {
      await useCase(email: email);
      return null;
    } catch (e) {
      return ErrorMapper.mapException(e);
    }
  }

  Future<Failure?> updateProfile({
    required String fullName,
    required String phoneNumber,
  }) async {
    final currentUser = state.user;
    final useCase = ref.read(updateUserProfileUseCaseProvider);
    if (useCase == null || currentUser == null) {
      return const ConfigurationFailure(
        'Cannot update profile while unauthenticated or unconfigured.',
      );
    }

    try {
      final updated = await useCase(
        uid: currentUser.uid,
        fullName: fullName,
        phoneNumber: phoneNumber,
      );
      state = AuthState.authenticated(user: updated);
      return null;
    } catch (e) {
      return ErrorMapper.mapException(e);
    }
  }

  Future<void> signOut() async {
    final useCase = ref.read(signOutUseCaseProvider);
    if (useCase == null) {
      state = const AuthState.unconfigured();
      return;
    }
    await useCase();
    state = const AuthState.unauthenticated();
  }
}

final authStateProvider = NotifierProvider<AuthStateNotifier, AuthState>(
  AuthStateNotifier.new,
);
