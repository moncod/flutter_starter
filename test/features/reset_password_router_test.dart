import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_starter/core/router/app_router.dart';
import 'package:flutter_starter/features/auth/domain/entities/auth_session.dart';
import 'package:flutter_starter/features/auth/domain/entities/user.dart';
import 'package:flutter_starter/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_starter/features/auth/presentation/controllers/auth_controller.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('public router opens a reset link and decodes its email', (
    tester,
  ) async {
    final repository = _RouterRepository();
    final controller = AuthController(authRepository: repository);
    final router = AppRouter.create(controller);
    router.go(
      '/reset-password?token=token%26part&email=user%2Btag%40example.com',
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthController>.value(
        value: controller,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Enter your new password.'), findsOneWidget);
    expect(router.routeInformationProvider.value.uri.path, '/reset-password');
    expect(
      router.routeInformationProvider.value.uri.queryParameters['email'],
      'user+tag@example.com',
    );
  });
}

class _RouterRepository implements AuthRepository {
  @override
  Future<String> forgotPassword({required String email}) =>
      throw UnimplementedError();
  @override
  Future<String> resetPassword({
    required String token,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) => throw UnimplementedError();
  @override
  Future<User> fetchCurrentUser() => throw UnimplementedError();
  @override
  Future<bool> hasStoredToken() async => false;
  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) => throw UnimplementedError();
  @override
  Future<AuthSession> loginWithApple() => throw UnimplementedError();
  @override
  Future<AuthSession> loginWithGoogle() => throw UnimplementedError();
  @override
  Future<void> logout() => throw UnimplementedError();
}
