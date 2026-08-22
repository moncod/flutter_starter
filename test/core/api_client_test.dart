import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_starter/core/config/app_config.dart';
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
}
