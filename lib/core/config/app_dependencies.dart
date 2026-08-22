import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../network/api_client.dart';
import '../storage/preferences_storage.dart';
import '../storage/secure_storage.dart';
import 'app_config.dart';

class AppDependencies {
  const AppDependencies({
    required this.config,
    required this.apiClient,
    required this.secureStorage,
    required this.preferencesStorage,
    required this.authController,
  });

  final AppConfig config;
  final ApiClient apiClient;
  final SecureStorage secureStorage;
  final PreferencesStorage preferencesStorage;
  final AuthController authController;
}
