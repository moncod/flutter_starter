import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/data/services/social_sign_in_service.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/notifications/data/datasources/notification_remote_data_source.dart';
import '../../features/notifications/data/repositories/notification_repository_impl.dart';
import '../../features/notifications/presentation/controllers/notification_controller.dart';
import '../notifications/device_token_manager.dart';
import '../notifications/notification_service.dart';
import '../network/api_client.dart';
import '../storage/preferences_storage.dart';
import '../storage/secure_storage.dart';
import 'app_config.dart';
import 'app_dependencies.dart';

abstract final class AppBootstrap {
  static Future<AppDependencies> initialize() async {
    final config = AppConfig.fromEnvironment();
    final secureStorage = SecureStorage();
    final preferencesStorage = await PreferencesStorage.create();
    final apiClient = ApiClient(config: config, secureStorage: secureStorage);
    final notificationService = NotificationService(preferencesStorage);
    await notificationService.initialize();
    final notificationRemoteDataSource = NotificationRemoteDataSourceImpl(
      apiClient,
    );
    final notificationRepository = NotificationRepositoryImpl(
      notificationRemoteDataSource,
    );
    final notificationController = NotificationController(
      notificationRepository,
    );
    final deviceTokenManager = DeviceTokenManagerImpl(
      notificationService,
      notificationRepository,
    );
    final authRemoteDataSource = AuthRemoteDataSourceImpl(apiClient);
    final authRepository = AuthRepositoryImpl(
      remoteDataSource: authRemoteDataSource,
      secureStorage: secureStorage,
      socialSignInService: SocialSignInService(),
    );
    final authController = AuthController(
      authRepository: authRepository,
      deviceTokenManager: deviceTokenManager,
    );
    return AppDependencies(
      config: config,
      apiClient: apiClient,
      secureStorage: secureStorage,
      preferencesStorage: preferencesStorage,
      authController: authController,
      notificationRepository: notificationRepository,
      notificationController: notificationController,
      notificationService: notificationService,
      deviceTokenManager: deviceTokenManager,
    );
  }
}
