import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_starter/core/config/app_config.dart';

void main() {
  test('default application configuration is valid', () {
    final config = AppConfig.fromEnvironment();

    expect(config.environment, AppEnvironment.development);
    expect(config.appName, 'Flutter Starter');
  });
}
