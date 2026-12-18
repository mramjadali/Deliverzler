import 'package:deliverzler/features/authentication/domain/entities/app_user.dart';
import 'package:deliverzler/features/authentication/domain/repositories/auth_repository.dart';

class ObserveAuthStateUseCase {
  const ObserveAuthStateUseCase(this._repository);

  final AuthRepository _repository;

  Stream<AppUser?> call() => _repository.authStateChanges();
}

class SignInWithEmailUseCase {
  const SignInWithEmailUseCase(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({required String email, required String password}) {
    return _repository.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }
}

class RegisterUserUseCase {
  const RegisterUserUseCase(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    bool registerAsRider = false,
  }) {
    return _repository.registerWithEmailAndPassword(
      fullName: fullName.trim(),
      email: email.trim(),
      phoneNumber: phoneNumber.trim(),
      password: password,
      registerAsRider: registerAsRider,
    );
  }
}

class SignInWithGoogleUseCase {
  const SignInWithGoogleUseCase(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call() => _repository.signInWithGoogle();
}

class SendPasswordResetUseCase {
  const SendPasswordResetUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call({required String email}) {
    return _repository.sendPasswordResetEmail(email: email.trim());
  }
}

class SignOutUseCase {
  const SignOutUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call() => _repository.signOut();
}

class UpdateUserProfileUseCase {
  const UpdateUserProfileUseCase(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({
    required String uid,
    required String fullName,
    required String phoneNumber,
  }) {
    return _repository.updateProfile(
      uid: uid,
      fullName: fullName.trim(),
      phoneNumber: phoneNumber.trim(),
    );
  }
}
