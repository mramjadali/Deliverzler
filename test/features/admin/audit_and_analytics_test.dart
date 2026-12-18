import 'package:deliverzler/features/admin/domain/entities/audit_log_entry.dart';
import 'package:deliverzler/features/admin/domain/entities/rider_profile.dart';
import 'package:deliverzler/features/authentication/domain/entities/app_user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Admin domain entities', () {
    test('RiderProfile reflects approval and suspension states', () {
      const pending = RiderProfile(
        uid: 'r1',
        fullName: 'Marcus',
        email: 'm@example.com',
        phoneNumber: '+92300',
        accountStatus: AccountStatus.pendingApproval,
      );
      expect(pending.isPending, isTrue);
      expect(pending.isApproved, isFalse);

      const suspended = RiderProfile(
        uid: 'r2',
        fullName: 'Ali',
        email: 'a@example.com',
        phoneNumber: '+92301',
        accountStatus: AccountStatus.suspended,
      );
      expect(suspended.isSuspended, isTrue);
      expect(suspended.isApproved, isFalse);
    });

    test('AuditLogEntry holds immutable actor and resource metadata', () {
      final entry = AuditLogEntry(
        id: 'log-1',
        actorId: 'admin-1',
        action: 'assign_rider',
        resourceType: 'delivery',
        resourceId: 'ord-101',
        timestamp: DateTime(2026, 12, 19),
        metadata: const {'riderId': 'rid-1'},
      );
      expect(entry.actorId, 'admin-1');
      expect(entry.action, 'assign_rider');
      expect(entry.metadata['riderId'], 'rid-1');
    });
  });
}
