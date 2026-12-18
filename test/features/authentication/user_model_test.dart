import 'package:deliverzler/features/authentication/data/models/user_model.dart';
import 'package:deliverzler/features/authentication/domain/entities/app_user.dart';
import 'package:deliverzler/shared/models/user_role.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UserModel serialization', () {
    test('parses valid customer map', () {
      final model = UserModel.fromMap(const {
        'fullName': 'Alex Morgan',
        'email': 'alex@example.com',
        'phoneNumber': '+15551234',
        'role': 'customer',
        'accountStatus': 'active',
      }, uid: 'uid-1');

      expect(model.uid, 'uid-1');
      expect(model.fullName, 'Alex Morgan');
      expect(model.role, UserRole.customer);
      expect(model.accountStatus, AccountStatus.active);
      expect(model.isActive, isTrue);
    });

    test('parses pending rider and handles missing fields safely', () {
      final model = UserModel.fromMap(const {
        'role': 'rider',
        'accountStatus': 'pendingApproval',
      }, uid: 'uid-2');

      expect(model.fullName, isEmpty);
      expect(model.role, UserRole.rider);
      expect(model.isPendingRider, isTrue);
      expect(model.isApprovedRider, isFalse);
    });

    test('toProfileUpdateMap excludes protected role and status fields', () {
      final updateMap = UserModel.toProfileUpdateMap(
        fullName: 'Updated Name',
        phoneNumber: '+15559999',
      );

      expect(updateMap.containsKey('fullName'), isTrue);
      expect(updateMap.containsKey('phoneNumber'), isTrue);
      expect(updateMap.containsKey('updatedAt'), isTrue);
      expect(updateMap.containsKey('role'), isFalse);
      expect(updateMap.containsKey('accountStatus'), isFalse);
      expect(updateMap.containsKey('uid'), isFalse);
    });
  });
}
