import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:deliverzler/features/authentication/domain/entities/app_user.dart';
import 'package:deliverzler/shared/models/user_role.dart';

/// Firestore serialization model for [AppUser].
class UserModel extends AppUser {
  const UserModel({
    required super.uid,
    required super.fullName,
    required super.email,
    required super.phoneNumber,
    required super.role,
    required super.accountStatus,
    super.profileImageUrl,
    super.createdAt,
    super.updatedAt,
  });

  factory UserModel.fromEntity(AppUser user) {
    return UserModel(
      uid: user.uid,
      fullName: user.fullName,
      email: user.email,
      phoneNumber: user.phoneNumber,
      role: user.role,
      accountStatus: user.accountStatus,
      profileImageUrl: user.profileImageUrl,
      createdAt: user.createdAt,
      updatedAt: user.updatedAt,
    );
  }

  factory UserModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data() ?? const <String, dynamic>{};
    return UserModel.fromMap(data, uid: snapshot.id);
  }

  factory UserModel.fromMap(Map<String, dynamic> map, {required String uid}) {
    return UserModel(
      uid: uid,
      fullName: (map['fullName'] as String?)?.trim() ?? '',
      email: (map['email'] as String?)?.trim() ?? '',
      phoneNumber: (map['phoneNumber'] as String?)?.trim() ?? '',
      role: _parseRole(map['role'] as String?),
      accountStatus: AccountStatus.fromString(map['accountStatus'] as String?),
      profileImageUrl: map['profileImageUrl'] as String?,
      createdAt: _parseTimestamp(map['createdAt']),
      updatedAt: _parseTimestamp(map['updatedAt']),
    );
  }

  static UserRole _parseRole(String? value) {
    return switch (value) {
      'customer' => UserRole.customer,
      'rider' => UserRole.rider,
      'admin' => UserRole.admin,
      _ => UserRole.customer,
    };
  }

  static DateTime? _parseTimestamp(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  /// Map used when creating a new user document in Firestore `users/{uid}`.
  Map<String, dynamic> toCreateMap() {
    return <String, dynamic>{
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'phoneNumber': phoneNumber,
      'role': role.name,
      'accountStatus': accountStatus.toFirestoreValue(),
      'profileImageUrl': profileImageUrl,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  /// Map used when a user updates permitted personal fields only.
  ///
  /// Protected fields (`uid`, `role`, `accountStatus`, `createdAt`) are
  /// intentionally excluded.
  static Map<String, dynamic> toProfileUpdateMap({
    required String fullName,
    required String phoneNumber,
  }) {
    return <String, dynamic>{
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
