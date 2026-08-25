import '../entities/app_notification.dart';
import '../entities/notification_page.dart';

abstract interface class NotificationRepository {
  Future<NotificationPage> getNotifications({int page = 1, int perPage = 20});
  Future<int> getUnreadCount();
  Future<AppNotification> markAsRead(String id);
  Future<void> markAllAsRead();
  Future<void> registerDeviceToken({
    required String token,
    required String platform,
    String? deviceName,
  });
  Future<void> removeDeviceToken(String token);
}
