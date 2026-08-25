import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/data/services/social_sign_in_service.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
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
    final authRemoteDataSource = AuthRemoteDataSourceImpl(apiClient);
    final authRepository = AuthRepositoryImpl(
      remoteDataSource: authRemoteDataSource,
      secureStorage: secureStorage,
      socialSignInService: SocialSignInService(),
    );
    final authController = AuthController(authRepository: authRepository);
    return AppDependencies(
      config: config,
      apiClient: apiClient,
      secureStorage: secureStorage,
      preferencesStorage: preferencesStorage,
      authController: authController,
    );
  }
}
