import '../entities/auth_session.dart';
import '../entities/user.dart';

abstract interface class AuthRepository {
  Future<AuthSession> login({required String email, required String password});
  Future<String> forgotPassword({required String email});
  Future<AuthSession> loginWithGoogle();
  Future<AuthSession> loginWithApple();
  Future<User> fetchCurrentUser();
  Future<bool> hasStoredToken();
  Future<void> logout();
}
