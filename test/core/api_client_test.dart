import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_starter/core/config/app_config.dart';
import 'package:flutter_starter/core/errors/app_error.dart';
import 'package:flutter_starter/core/network/api_client.dart';
import 'package:flutter_starter/core/storage/secure_storage.dart';

void main() {
  test('configures the Laravel versioned API base URL and JSON headers', () {
    final client = ApiClient(
      config: const AppConfig(
        environment: AppEnvironment.development,
        appName: 'Flutter Starter',
        apiBaseUrl: 'https://api.example.test/',
      ),
      secureStorage: SecureStorage(),
    );

    expect(client.dio.options.baseUrl, 'https://api.example.test/api/v1');
    expect(client.dio.options.headers['Accept'], 'application/json');
    expect(client.dio.options.headers['Content-Type'], 'application/json');
  });

  test(
    'maps Laravel validation responses to a structured application error',
    () {
      final client = ApiClient(
        config: const AppConfig(
          environment: AppEnvironment.development,
          appName: 'Flutter Starter',
          apiBaseUrl: 'https://api.example.test',
        ),
        secureStorage: SecureStorage(),
      );
      final error = DioException(
        requestOptions: RequestOptions(path: '/auth/login'),
        response: Response(
          requestOptions: RequestOptions(path: '/auth/login'),
          statusCode: 422,
          data: {
            'message': 'The given data was invalid.',
            'errors': {
              'email': ['The email field is required.'],
            },
          },
        ),
        type: DioExceptionType.badResponse,
      );

      final mapped = client.mapError(error);

      expect(mapped.type.name, 'validation');
      expect(mapped.fieldErrors['email'], ['The email field is required.']);
    },
  );

  test('maps rate limiting to a safe application error', () {
    final client = ApiClient(
      config: const AppConfig(
        environment: AppEnvironment.development,
        appName: 'Flutter Starter',
        apiBaseUrl: 'https://api.example.test',
      ),
      secureStorage: SecureStorage(),
    );
    final options = RequestOptions(path: '/auth/reset-password');

    final mapped = client.mapError(
      DioException(
        requestOptions: options,
        response: Response(
          requestOptions: options,
          statusCode: 429,
          headers: Headers.fromMap({
            'retry-after': ['720'],
          }),
          data: {'message': 'Too many requests.', 'errors': {}},
        ),
        type: DioExceptionType.badResponse,
      ),
    );

    expect(mapped.type.name, 'rateLimited');
    expect(mapped.message, 'Too many requests.');
    expect(mapped.retryAfterSeconds, 720);
  });

  test('does not invent retry metadata when Retry-After is absent', () {
    final client = ApiClient(
      config: const AppConfig(
        environment: AppEnvironment.development,
        appName: 'Flutter Starter',
        apiBaseUrl: 'https://api.example.test',
      ),
      secureStorage: SecureStorage(),
    );
    final options = RequestOptions(path: '/auth/forgot-password');

    final mapped = client.mapError(
      DioException(
        requestOptions: options,
        response: Response(
          requestOptions: options,
          statusCode: 429,
          data: {'message': 'Please wait before trying again.', 'errors': {}},
        ),
        type: DioExceptionType.badResponse,
      ),
    );

    expect(mapped.type, AppErrorType.rateLimited);
    expect(mapped.retryAfterSeconds, isNull);
  });

  test('maps connection failures without exposing Dio details', () {
    final client = ApiClient(
      config: const AppConfig(
        environment: AppEnvironment.development,
        appName: 'Flutter Starter',
        apiBaseUrl: 'https://api.example.test',
      ),
      secureStorage: SecureStorage(),
    );

    final mapped = client.mapError(
      DioException(
        requestOptions: RequestOptions(path: '/auth/reset-password'),
        type: DioExceptionType.connectionError,
      ),
    );

    expect(mapped.type.name, 'network');
    expect(mapped.message, 'Unable to reach the server.');
  });
}
