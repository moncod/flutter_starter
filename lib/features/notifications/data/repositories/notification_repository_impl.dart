import '../../domain/entities/app_notification.dart';
import '../../domain/entities/notification_page.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/notification_remote_data_source.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl(this._remoteDataSource);
  final NotificationRemoteDataSource _remoteDataSource;

  @override
  Future<NotificationPage> getNotifications({int page = 1, int perPage = 20}) =>
      _remoteDataSource.getNotifications(page: page, perPage: perPage);
  @override
  Future<int> getUnreadCount() => _remoteDataSource.getUnreadCount();
  @override
  Future<AppNotification> markAsRead(String id) =>
      _remoteDataSource.markAsRead(id);
  @override
  Future<void> markAllAsRead() => _remoteDataSource.markAllAsRead();
  @override
  Future<void> registerDeviceToken({
    required String token,
    required String platform,
    String? deviceName,
  }) => _remoteDataSource.registerDeviceToken(
    token: token,
    platform: platform,
    deviceName: deviceName,
  );
  @override
  Future<void> removeDeviceToken(String token) =>
      _remoteDataSource.removeDeviceToken(token);
}
