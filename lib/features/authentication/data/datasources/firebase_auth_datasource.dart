import 'package:deliverzler/core/exceptions/app_exceptions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Low-level wrapper around [FirebaseAuth] and [GoogleSignIn].
class FirebaseAuthDataSource {
  FirebaseAuthDataSource(this._firebaseAuth, this._googleSignIn);

  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  bool _googleInitialized = false;

  Stream<User?> authStateChanges() => _firebaseAuth.authStateChanges();

  User? get currentUser => _firebaseAuth.currentUser;

  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      return await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthException(e);
    } catch (e) {
      throw AuthException('Unable to sign in. Please try again.', cause: e);
    }
  }

  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      return await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthException(e);
    } catch (e) {
      throw AuthException(
        'Unable to create account. Please try again.',
        cause: e,
      );
    }
  }

  Future<UserCredential> signInWithGoogle() async {
    try {
      if (!_googleInitialized) {
        await _googleSignIn.initialize();
        _googleInitialized = true;
      }

      final account = await _googleSignIn.authenticate();
      final auth = account.authentication;
      if (auth.idToken == null) {
        throw const AuthException(
          'Google Sign-In did not return a valid identity token.',
          code: 'missing-google-token',
        );
      }

      final credential = GoogleAuthProvider.credential(idToken: auth.idToken);
      return await _firebaseAuth.signInWithCredential(credential);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw AuthException(
          'Google Sign-In was cancelled.',
          code: 'google-sign-in-cancelled',
          cause: e,
        );
      }
      throw AuthException(
        'Google Sign-In failed. Please try again.',
        code: 'google-sign-in-failed',
        cause: e,
      );
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthException(e);
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException(
        'Unable to complete Google Sign-In.',
        code: 'google-sign-in-error',
        cause: e,
      );
    }
  }

  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthException(e);
    } catch (e) {
      throw AuthException('Unable to send password reset email.', cause: e);
    }
  }

  Future<void> signOut() async {
    try {
      if (_googleInitialized) {
        await _googleSignIn.signOut();
      }
      await _firebaseAuth.signOut();
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthException(e);
    } catch (e) {
      throw AuthException('Unable to sign out.', cause: e);
    }
  }

  /// Checks whether the user's Firebase ID token carries a trusted admin claim.
  Future<bool> hasAdminClaim(User user) async {
    try {
      final tokenResult = await user.getIdTokenResult();
      final claims = tokenResult.claims;
      if (claims == null) return false;
      return claims['admin'] == true || claims['role'] == 'admin';
    } catch (_) {
      return false;
    }
  }

  AppException _mapFirebaseAuthException(FirebaseAuthException e) {
    return switch (e.code) {
      'invalid-email' => AuthException(
        'The email address format is invalid.',
        code: e.code,
        cause: e,
      ),
      'wrong-password' || 'invalid-credential' => AuthException(
        'Incorrect email or password.',
        code: e.code,
        cause: e,
      ),
      'user-not-found' => AuthException(
        'No account found for that email address.',
        code: e.code,
        cause: e,
      ),
      'email-already-in-use' => AuthException(
        'An account is already registered with this email.',
        code: e.code,
        cause: e,
      ),
      'weak-password' => AuthException(
        'Please choose a stronger password.',
        code: e.code,
        cause: e,
      ),
      'user-disabled' => AuthException(
        'This account has been disabled. Please contact support.',
        code: e.code,
        cause: e,
      ),
      'user-token-expired' || 'requires-recent-login' => AuthException(
        'Your session has expired. Please sign in again.',
        code: e.code,
        cause: e,
      ),
      'network-request-failed' => NetworkException(
        'Network error. Check your internet connection and try again.',
        e,
      ),
      _ => AuthException(
        'Authentication failed. Please try again.',
        code: e.code,
        cause: e,
      ),
    };
  }
}
