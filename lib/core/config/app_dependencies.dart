import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/notifications/domain/repositories/notification_repository.dart';
import '../../features/notifications/presentation/controllers/notification_controller.dart';
import '../notifications/device_token_manager.dart';
import '../notifications/notification_service.dart';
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
    required this.notificationRepository,
    required this.notificationController,
    required this.notificationService,
    required this.deviceTokenManager,
  });

  final AppConfig config;
  final ApiClient apiClient;
  final SecureStorage secureStorage;
  final PreferencesStorage preferencesStorage;
  final AuthController authController;
  final NotificationRepository notificationRepository;
  final NotificationController notificationController;
  final NotificationService notificationService;
  final DeviceTokenManager deviceTokenManager;
}
