import 'package:dio/dio.dart';

import '../../../../core/errors/app_error.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/entities/notification_page.dart';
import '../models/notification_model.dart';

abstract interface class NotificationRemoteDataSource {
  Future<NotificationPage> getNotifications({
    required int page,
    required int perPage,
  });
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

class NotificationRemoteDataSourceImpl implements NotificationRemoteDataSource {
  NotificationRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<NotificationPage> getNotifications({
    required int page,
    required int perPage,
  }) => _mapped(() async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      '/notifications',
      queryParameters: {'page': page, 'per_page': perPage},
    );
    final body = response.data!;
    final data = (body['data'] as List? ?? const [])
        .whereType<Map>()
        .map(
          (item) => NotificationModel.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList(growable: false);
    final meta = Map<String, dynamic>.from(body['meta'] as Map? ?? const {});
    return NotificationPage(
      items: data,
      currentPage: meta['current_page'] as int? ?? page,
      lastPage: meta['last_page'] as int? ?? page,
      perPage: meta['per_page'] as int? ?? perPage,
      total: meta['total'] as int? ?? data.length,
    );
  });

  @override
  Future<int> getUnreadCount() => _mapped(() async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      '/notifications/unread-count',
    );
    final data = Map<String, dynamic>.from(
      response.data?['data'] as Map? ?? const {},
    );
    return data['count'] as int? ?? 0;
  });

  @override
  Future<AppNotification> markAsRead(String id) => _mapped(() async {
    final response = await _apiClient.dio.patch<Map<String, dynamic>>(
      '/notifications/$id/read',
    );
    return NotificationModel.fromJson(
      Map<String, dynamic>.from(response.data!['data'] as Map),
    );
  });

  @override
  Future<void> markAllAsRead() => _mapped(() async {
    await _apiClient.dio.post<void>('/notifications/read-all');
  });

  @override
  Future<void> registerDeviceToken({
    required String token,
    required String platform,
    String? deviceName,
  }) => _mapped(() async {
    await _apiClient.dio.post<void>(
      '/device-tokens',
      data: {'token': token, 'platform': platform, 'device_name': ?deviceName},
    );
  });

  @override
  Future<void> removeDeviceToken(String token) => _mapped(() async {
    await _apiClient.dio.delete<void>('/device-tokens', data: {'token': token});
  });

  Future<T> _mapped<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (error) {
      if (error.error is AppError) throw error.error!;
      rethrow;
    }
  }
}
