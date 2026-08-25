import '../../domain/entities/auth_session.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../../core/storage/secure_storage.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/login_request_model.dart';
import '../models/reset_password_request_model.dart';
import '../services/social_sign_in_service.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required SecureStorage secureStorage,
    required SocialSignInService socialSignInService,
  }) : _remoteDataSource = remoteDataSource,
       _secureStorage = secureStorage,
       _socialSignInService = socialSignInService;

  final AuthRemoteDataSource _remoteDataSource;
  final SecureStorage _secureStorage;
  final SocialSignInService _socialSignInService;

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final response = await _remoteDataSource.login(
      LoginRequestModel(email: email, password: password),
    );
    await _secureStorage.writeAuthToken(response.token);
    return AuthSession(accessToken: response.token, user: response.user);
  }

  @override
  Future<User> fetchCurrentUser() => _remoteDataSource.currentUser();

  @override
  Future<String> forgotPassword({required String email}) =>
      _remoteDataSource.forgotPassword(email);

  @override
  Future<String> resetPassword({
    required String token,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) => _remoteDataSource.resetPassword(
    ResetPasswordRequestModel(
      token: token,
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
    ),
  );

  @override
  Future<AuthSession> loginWithGoogle() async =>
      _socialLogin('google', await _socialSignInService.google());

  @override
  Future<AuthSession> loginWithApple() async =>
      _socialLogin('apple', await _socialSignInService.apple());

  Future<AuthSession> _socialLogin(
    String provider,
    SocialCredential credential,
  ) async {
    final response = await _remoteDataSource.socialLogin(provider, {
      'id_token': credential.idToken,
      if (credential.nonce != null) 'nonce': credential.nonce,
      if (credential.name != null) 'name': credential.name,
    });
    await _secureStorage.writeAuthToken(response.token);
    return AuthSession(accessToken: response.token, user: response.user);
  }

  @override
  Future<bool> hasStoredToken() async =>
      (await _secureStorage.readAuthToken())?.isNotEmpty ?? false;

  @override
  Future<void> logout() async {
    try {
      await _remoteDataSource.logout();
    } finally {
      await _secureStorage.clearAuthToken();
    }
  }
}
