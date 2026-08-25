import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../errors/app_error.dart';
import '../storage/secure_storage.dart';

class ApiClient {
  ApiClient({required AppConfig config, required SecureStorage secureStorage})
    : _secureStorage = secureStorage,
      dio = Dio(
        BaseOptions(
          baseUrl: config.apiV1BaseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 20),
          sendTimeout: const Duration(seconds: 20),
          headers: const {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: _attachAuthorization,
        onError: _handleError,
      ),
    );
  }

  Future<void> _handleError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    if (error.response?.statusCode == 401) {
      await _secureStorage.clearAuthToken();
    }
    handler.reject(error.copyWith(error: mapError(error)));
  }

  final SecureStorage _secureStorage;
  final Dio dio;

  Future<void> _attachAuthorization(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _secureStorage.readAuthToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  AppError mapError(DioException error) => switch (error.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => const AppError(
      AppErrorType.timeout,
      'The request timed out. Please try again.',
    ),
    DioExceptionType.connectionError => const AppError(
      AppErrorType.network,
      'Unable to reach the server.',
    ),
    DioExceptionType.badResponse => _responseError(error),
    _ => const AppError(AppErrorType.unknown, 'An unexpected error occurred.'),
  };

  AppError _responseError(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;
    final body = data is Map
        ? Map<String, dynamic>.from(data)
        : const <String, dynamic>{};
    final message = body['message'] is String
        ? body['message'] as String
        : 'The server could not process the request.';
    final type = statusCode != null && statusCode >= 500
        ? AppErrorType.server
        : switch (statusCode) {
            400 => AppErrorType.badRequest,
            401 => AppErrorType.authentication,
            403 => AppErrorType.forbidden,
            404 => AppErrorType.notFound,
            422 => AppErrorType.validation,
            429 => AppErrorType.rateLimited,
            _ => AppErrorType.api,
          };
    return AppError(
      type,
      message,
      statusCode: statusCode,
      retryAfterSeconds: statusCode == 429 ? _retryAfterSeconds(error) : null,
      fieldErrors: _fieldErrors(body['errors']),
    );
  }

  int? _retryAfterSeconds(DioException error) {
    final value = error.response?.headers.value('retry-after');
    if (value == null) return null;
    final seconds = int.tryParse(value.trim());
    return seconds != null && seconds > 0 ? seconds : null;
  }

  Map<String, List<String>> _fieldErrors(Object? value) {
    if (value is! Map) return const {};
    return value.map((key, errors) {
      final messages = errors is List
          ? errors.whereType<String>().toList(growable: false)
          : <String>[];
      return MapEntry(key.toString(), messages);
    });
  }
}
