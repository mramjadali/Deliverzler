import 'package:cloud_firestore/cloud_firestore.dart';

/// Immutable audit trail record for sensitive operations.
class AuditLogEntry {
  const AuditLogEntry({
    required this.id,
    required this.actorId,
    required this.action,
    required this.resourceType,
    required this.resourceId,
    required this.timestamp,
    this.metadata = const {},
  });

  final String id;
  final String actorId;
  final String action;
  final String resourceType;
  final String resourceId;
  final DateTime timestamp;
  final Map<String, dynamic> metadata;

  factory AuditLogEntry.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final ts = data['timestamp'];
    return AuditLogEntry(
      id: doc.id,
      actorId: (data['actorId'] as String?) ?? '',
      action: (data['action'] as String?) ?? '',
      resourceType: (data['resourceType'] as String?) ?? '',
      resourceId: (data['resourceId'] as String?) ?? '',
      timestamp: ts is Timestamp ? ts.toDate() : DateTime.now(),
      metadata: (data['metadata'] as Map<String, dynamic>?) ?? const {},
    );
  }
}

/// Read-only admin audit log repository (audit records are append-only on server).
class FirestoreAuditLogRepository {
  FirestoreAuditLogRepository(this._firestore);

  final FirebaseFirestore _firestore;

  Stream<List<AuditLogEntry>> watchRecentLogs({int limit = 50}) {
    return _firestore
        .collection('audit_logs')
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map(AuditLogEntry.fromFirestore).toList());
  }
}
