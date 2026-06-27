import '../../../../shared/models/result.dart';
import '../entities/notification_entity.dart';

abstract class NotificationsRepository {
  Future<AppResult<void>> sendNotification({
    required String userId,
    required String title,
    required String body,
    required NotificationType type,
    Map<String, String> data,
  });

  Future<AppResult<List<NotificationEntity>>> getNotifications(String userId);
  Future<AppResult<void>> markAsRead(String notificationId);
  Stream<List<NotificationEntity>> watchUnreadNotifications(String userId);
}
