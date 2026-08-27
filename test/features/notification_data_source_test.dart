import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_starter/core/config/app_config.dart';
import 'package:flutter_starter/core/errors/app_error.dart';
import 'package:flutter_starter/core/network/api_client.dart';
import 'package:flutter_starter/core/storage/secure_storage.dart';
import 'package:flutter_starter/features/notifications/data/datasources/notification_remote_data_source.dart';

void main() {
  late ApiClient client;
  late _NotificationAdapter adapter;
  late NotificationRemoteDataSourceImpl source;

  setUp(() {
    client = ApiClient(
      config: const AppConfig(
        environment: AppEnvironment.development,
        appName: 'Test',
        apiBaseUrl: 'https://api.example.test',
      ),
      secureStorage: SecureStorage(),
    );
    client.dio.interceptors.clear();
    adapter = _NotificationAdapter();
    client.dio.httpClientAdapter = adapter;
    source = NotificationRemoteDataSourceImpl(client);
  });

  test('parses notification list pagination and unread count', () async {
    final page = await source.getNotifications(page: 2, perPage: 10);
    expect(page.currentPage, 2);
    expect(page.lastPage, 3);
    expect(page.perPage, 10);
    expect(page.total, 21);
    expect(page.items.map((item) => item.type), [
      'new_login',
      'password_changed',
    ]);
    expect(page.items.first.title, 'New Login');
    expect(page.items.first.isRead, isFalse);

    expect(await source.getUnreadCount(), 4);
  });

  test('calls read, read-all, register and remove endpoints', () async {
    final item = await source.markAsRead('notification-1');
    expect(item.isRead, isTrue);
    await source.markAllAsRead();
    await source.registerDeviceToken(token: 'new-token', platform: 'ios');
    await source.removeDeviceToken('new-token');

    expect(
      adapter.requests.map((item) => '${item.method} ${item.path}'),
      containsAll([
        'PATCH /notifications/notification-1/read',
        'POST /notifications/read-all',
        'POST /device-tokens',
        'DELETE /device-tokens',
      ]),
    );
  });

  test('unwraps mapped API errors', () async {
    adapter.fail = true;
    expect(
      () => source.getNotifications(page: 1, perPage: 20),
      throwsA(
        isA<AppError>().having(
          (error) => error.type,
          'type',
          AppErrorType.server,
        ),
      ),
    );
  });
}

class _NotificationAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];
  bool fail = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (fail) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        error: const AppError(
          AppErrorType.server,
          'Server unavailable.',
          statusCode: 500,
        ),
      );
    }
    final body = switch (options.path) {
      '/notifications' => {
        'success': true,
        'message': 'Notifications retrieved successfully.',
        'data': [
          {
            'id': 'notification-1',
            'type': 'new_login',
            'title': 'New Login',
            'body': 'A new login to your account was detected.',
            'data': {'route': '/notifications'},
            'is_read': false,
            'read_at': null,
            'created_at': '2026-08-25T00:00:00Z',
          },
          {
            'id': 'notification-2',
            'type': 'password_changed',
            'title': 'Password Changed',
            'body': 'Your account password was changed successfully.',
            'data': {'route': '/notifications'},
            'is_read': false,
            'read_at': null,
            'created_at': '2026-08-25T00:01:00Z',
          },
        ],
        'meta': {
          'current_page': 2,
          'last_page': 3,
          'per_page': 10,
          'total': 21,
        },
      },
      '/notifications/unread-count' => {
        'success': true,
        'message': 'Count retrieved.',
        'data': {'count': 4},
      },
      '/notifications/notification-1/read' => {
        'success': true,
        'message': 'Read.',
        'data': {
          'id': 'notification-1',
          'type': 'security',
          'title': 'Security update',
          'body': 'Your account changed.',
          'data': {},
          'is_read': true,
          'read_at': '2026-08-25T01:00:00Z',
          'created_at': '2026-08-25T00:00:00Z',
        },
      },
      _ => {'success': true, 'message': 'OK', 'data': null},
    };
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
