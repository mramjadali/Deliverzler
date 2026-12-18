/// Domain entity for an in-app / push notification.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    required this.isRead,
    required this.createdAt,
    this.referenceId,
  });

  final String id;
  final String userId;
  final String title;
  final String body;
  final String type;
  final bool isRead;
  final DateTime createdAt;
  final String? referenceId;
}

/// Contract for FCM registration and notification history.
abstract interface class NotificationRepository {
  Future<void> initializeForUser(String uid);

  Stream<List<AppNotification>> watchNotifications(String uid);

  Future<void> markAsRead({
    required String uid,
    required String notificationId,
  });
}
