import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:deliverzler/core/logger/app_logger.dart';
import 'package:deliverzler/features/notifications/domain/entities/app_notification.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// FCM + Firestore implementation of [NotificationRepository].
class FcmNotificationRepository implements NotificationRepository {
  FcmNotificationRepository(this._messaging, this._firestore);

  final FirebaseMessaging _messaging;
  final FirebaseFirestore _firestore;
  StreamSubscription<String>? _tokenSub;

  @override
  Future<void> initializeForUser(String uid) async {
    final settings = await _messaging.requestPermission();
    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      AppLogger.warning('Push notification permission denied by user.');
      return;
    }

    await _tokenSub?.cancel();
    _tokenSub = _messaging.onRegistered.listen((newToken) {
      _saveToken(uid, newToken);
    });
    await _messaging.register();
  }

  Future<void> _saveToken(String uid, String token) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('fcm_tokens')
        .doc(token)
        .set({'token': token, 'updatedAt': FieldValue.serverTimestamp()});
  }

  @override
  Stream<List<AppNotification>> watchNotifications(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map(
          (snap) => snap.docs.map((doc) {
            final data = doc.data();
            final ts = data['createdAt'];
            return AppNotification(
              id: doc.id,
              userId: uid,
              title: (data['title'] as String?) ?? '',
              body: (data['body'] as String?) ?? '',
              type: (data['type'] as String?) ?? 'general',
              isRead: (data['isRead'] as bool?) ?? false,
              referenceId: data['referenceId'] as String?,
              createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
            );
          }).toList(),
        );
  }

  @override
  Future<void> markAsRead({
    required String uid,
    required String notificationId,
  }) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('notifications')
        .doc(notificationId)
        .update({'isRead': true});
  }

  void dispose() {
    _tokenSub?.cancel();
  }
}
