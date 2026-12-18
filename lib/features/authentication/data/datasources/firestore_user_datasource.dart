import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:deliverzler/core/exceptions/app_exceptions.dart';
import 'package:deliverzler/features/authentication/data/models/user_model.dart';

/// Firestore data source for `users/{uid}` profile documents.
class FirestoreUserDataSource {
  FirestoreUserDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  Future<UserModel?> getUser(String uid) async {
    try {
      final doc = await _users.doc(uid).get();
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    } on FirebaseException catch (e) {
      throw _mapFirestoreException(e);
    } catch (e) {
      throw ServerException('Failed to load user profile.', cause: e);
    }
  }

  Stream<UserModel?> watchUser(String uid) {
    return _users.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    });
  }

  Future<void> createUser(UserModel user) async {
    try {
      await _users.doc(user.uid).set(user.toCreateMap());
    } on FirebaseException catch (e) {
      throw _mapFirestoreException(e);
    } catch (e) {
      throw ServerException('Failed to create user profile.', cause: e);
    }
  }

  Future<UserModel> updateProfile({
    required String uid,
    required String fullName,
    required String phoneNumber,
  }) async {
    try {
      await _users
          .doc(uid)
          .update(
            UserModel.toProfileUpdateMap(
              fullName: fullName,
              phoneNumber: phoneNumber,
            ),
          );
      final updated = await getUser(uid);
      if (updated == null) {
        throw const ServerException(
          'User profile was not found after update.',
          code: 'missing-profile',
        );
      }
      return updated;
    } on FirebaseException catch (e) {
      throw _mapFirestoreException(e);
    } on AppException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to update user profile.', cause: e);
    }
  }

  AppException _mapFirestoreException(FirebaseException e) {
    return switch (e.code) {
      'permission-denied' => PermissionException(
        'You do not have permission to access this profile.',
        code: e.code,
        cause: e,
      ),
      'unavailable' => NetworkException(
        'Service temporarily unavailable. Check your connection.',
        e,
      ),
      _ => ServerException(
        'Unable to sync user profile.',
        code: e.code,
        cause: e,
      ),
    };
  }
}
