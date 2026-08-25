import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:flutter_starter/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:flutter_starter/features/auth/domain/entities/auth_session.dart';
import 'package:flutter_starter/features/auth/domain/entities/user.dart';
import 'package:flutter_starter/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_starter/features/auth/presentation/controllers/auth_controller.dart';

void main() {
  testWidgets('dashboard presents its placeholder content', (tester) async {
    final controller = AuthController(authRepository: _TestAuthRepository());
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: controller,
        child: const MaterialApp(home: DashboardScreen()),
      ),
    );

    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Item 01'), findsOneWidget);
  });
}

class _TestAuthRepository implements AuthRepository {
  @override
  Future<String> forgotPassword({required String email}) async =>
      'If an account exists for that email, a password reset link has been sent.';

  @override
  Future<String> resetPassword({
    required String token,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async => 'Password reset successfully.';

  @override
  Future<User> fetchCurrentUser() async =>
      const User(id: 1, name: 'John Doe', email: 'john@example.com');

  @override
  Future<bool> hasStoredToken() async => false;

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async => const AuthSession(
    accessToken: 'token',
    user: User(id: 1, name: 'John Doe', email: 'john@example.com'),
  );

  @override
  Future<AuthSession> loginWithGoogle() => login(email: '', password: '');

  @override
  Future<AuthSession> loginWithApple() => login(email: '', password: '');

  @override
  Future<void> logout() async {}
}
