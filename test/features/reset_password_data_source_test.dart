import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_starter/core/config/app_config.dart';
import 'package:flutter_starter/core/errors/app_error.dart';
import 'package:flutter_starter/core/network/api_client.dart';
import 'package:flutter_starter/core/storage/secure_storage.dart';
import 'package:flutter_starter/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:flutter_starter/features/auth/data/models/reset_password_request_model.dart';

void main() {
  test('posts the complete reset payload to the versioned endpoint', () async {
    final client = ApiClient(
      config: const AppConfig(
        environment: AppEnvironment.development,
        appName: 'Test',
        apiBaseUrl: 'https://api.example.test',
      ),
      secureStorage: SecureStorage(),
    );
    client.dio.interceptors.clear();
    final adapter = _RecordingAdapter();
    client.dio.httpClientAdapter = adapter;
    final source = AuthRemoteDataSourceImpl(client);

    final message = await source.resetPassword(
      const ResetPasswordRequestModel(
        token: 'reset-token',
        email: 'user+tag@example.com',
        password: 'new-password',
        passwordConfirmation: 'new-password',
      ),
    );

    expect(adapter.options?.path, '/auth/reset-password');
    expect(adapter.options?.uri.path, '/api/v1/auth/reset-password');
    expect(adapter.options?.data, {
      'token': 'reset-token',
      'email': 'user+tag@example.com',
      'password': 'new-password',
      'password_confirmation': 'new-password',
    });
    expect(message, 'Password reset successfully.');
  });

  test(
    'unwraps centrally mapped reset errors for presentation state',
    () async {
      final client = ApiClient(
        config: const AppConfig(
          environment: AppEnvironment.development,
          appName: 'Test',
          apiBaseUrl: 'https://api.example.test',
        ),
        secureStorage: SecureStorage(),
      );
      client.dio.interceptors.clear();
      client.dio.httpClientAdapter = _ErrorAdapter();
      final source = AuthRemoteDataSourceImpl(client);

      expect(
        () => source.resetPassword(
          const ResetPasswordRequestModel(
            token: 'expired',
            email: 'user@example.com',
            password: 'new-password',
            passwordConfirmation: 'new-password',
          ),
        ),
        throwsA(
          isA<AppError>().having(
            (error) => error.message,
            'message',
            'This password reset link is invalid or has expired.',
          ),
        ),
      );
    },
  );
}

class _RecordingAdapter implements HttpClientAdapter {
  RequestOptions? options;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    this.options = options;
    return ResponseBody.fromString(
      jsonEncode({
        'success': true,
        'message': 'Password reset successfully.',
        'data': null,
      }),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _ErrorAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => throw DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    error: const AppError(
      AppErrorType.validation,
      'This password reset link is invalid or has expired.',
      statusCode: 422,
    ),
  );

  @override
  void close({bool force = false}) {}
}
