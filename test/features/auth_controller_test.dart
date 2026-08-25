import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_starter/core/errors/app_error.dart';
import 'package:flutter_starter/core/notifications/device_token_manager.dart';
import 'package:flutter_starter/features/auth/domain/entities/auth_session.dart';
import 'package:flutter_starter/features/auth/domain/entities/user.dart';
import 'package:flutter_starter/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_starter/features/auth/presentation/controllers/auth_controller.dart';

void main() {
  const user = User(id: 1, name: 'John Doe', email: 'john@example.com');

  test('login stores the authenticated user in presentation state', () async {
    final controller = AuthController(authRepository: _FakeAuthRepository());

    final result = await controller.login(
      email: 'john@example.com',
      password: 'password',
    );

    expect(result, isTrue);
    expect(controller.isAuthenticated.value, isTrue);
    expect(controller.currentUser.value?.email, user.email);
  });

  test(
    'Google login feeds the same authenticated presentation state',
    () async {
      final controller = AuthController(authRepository: _FakeAuthRepository());

      final result = await controller.loginWithGoogle();

      expect(result, isTrue);
      expect(controller.isAuthenticated.value, isTrue);
      expect(controller.currentUser.value?.email, 'john@example.com');
    },
  );

  test('Laravel validation errors are available by field', () async {
    final controller = AuthController(
      authRepository: _FakeAuthRepository(
        loginError: const AppError(
          AppErrorType.validation,
          'The given data was invalid.',
          statusCode: 422,
          fieldErrors: {
            'email': ['The email field is required.'],
          },
        ),
      ),
    );

    final result = await controller.login(email: '', password: 'password');

    expect(result, isFalse);
    expect(controller.errorMessage.value, 'The given data was invalid.');
    expect(
      controller.validationErrors['email'],
      'The email field is required.',
    );
  });

  test(
    'forgot password exposes its success message and loading ends',
    () async {
      final repository = _FakeAuthRepository();
      final controller = AuthController(authRepository: repository);

      final result = await controller.forgotPassword(email: 'john@example.com');

      expect(result, isTrue);
      expect(repository.forgotPasswordCalls, 1);
      expect(controller.isLoading.value, isFalse);
      expect(controller.forgotPasswordSuccess.value, contains('reset link'));
      expect(controller.resendCooldownSeconds.value, 60);
      expect(controller.canResend, isFalse);
      controller.dispose();
    },
  );

  test('forgot password exposes API field errors', () async {
    final controller = AuthController(
      authRepository: _FakeAuthRepository(
        forgotPasswordError: const AppError(
          AppErrorType.validation,
          'The given data was invalid.',
          statusCode: 422,
          fieldErrors: {
            'email': ['The email field is invalid.'],
          },
        ),
      ),
    );

    final result = await controller.forgotPassword(email: 'bad');

    expect(result, isFalse);
    expect(controller.isLoading.value, isFalse);
    expect(controller.validationErrors['email'], 'The email field is invalid.');
  });

  testWidgets('forgot password cooldown reaches zero and enables resend', (
    tester,
  ) async {
    final controller = AuthController(
      authRepository: _FakeAuthRepository(),
      forgotPasswordCooldown: const Duration(seconds: 2),
    );

    await controller.forgotPassword(email: 'john@example.com');
    expect(controller.resendCooldownSeconds.value, 2);
    expect(controller.canResend, isFalse);

    await tester.pump(const Duration(seconds: 1));
    expect(controller.resendCooldownSeconds.value, 1);
    await tester.pump(const Duration(seconds: 1));
    expect(controller.resendCooldownSeconds.value, 0);
    expect(controller.canResend, isTrue);
    controller.dispose();
  });

  test(
    'server retry duration starts cooldown while safe message remains',
    () async {
      final controller = AuthController(
        authRepository: _FakeAuthRepository(
          forgotPasswordError: const AppError(
            AppErrorType.rateLimited,
            'Too many password reset requests. Please try again later.',
            statusCode: 429,
            retryAfterSeconds: 720,
          ),
        ),
      );

      expect(
        await controller.forgotPassword(email: 'john@example.com'),
        isFalse,
      );
      expect(controller.errorMessage.value, contains('Too many'));
      expect(controller.resendCooldownSeconds.value, 720);
      controller.dispose();
    },
  );

  test('429 without Retry-After does not invent a cooldown', () async {
    final controller = AuthController(
      authRepository: _FakeAuthRepository(
        forgotPasswordError: const AppError(
          AppErrorType.rateLimited,
          'Please wait before trying again.',
          statusCode: 429,
        ),
      ),
    );

    await controller.forgotPassword(email: 'john@example.com');
    expect(controller.errorMessage.value, 'Please wait before trying again.');
    expect(controller.resendCooldownSeconds.value, 0);
    controller.dispose();
  });

  test('duplicate in-flight forgot password submissions are ignored', () async {
    final completer = Completer<String>();
    final repository = _FakeAuthRepository(forgotPasswordCompleter: completer);
    final controller = AuthController(authRepository: repository);

    final first = controller.forgotPassword(email: 'john@example.com');
    final second = await controller.forgotPassword(email: 'john@example.com');

    expect(second, isFalse);
    expect(repository.forgotPasswordCalls, 1);
    completer.complete('Reset link sent.');
    expect(await first, isTrue);
    controller.dispose();
  });

  test(
    'login registers and logout unregisters the current push token',
    () async {
      final manager = _FakeDeviceTokenManager();
      final controller = AuthController(
        authRepository: _FakeAuthRepository(),
        deviceTokenManager: manager,
      );

      await controller.login(email: 'john@example.com', password: 'password');
      expect(manager.registrations, 1);
      await controller.logout();
      expect(manager.removals, 1);
    },
  );

  test(
    'restore session verifies the stored token through current user',
    () async {
      final controller = AuthController(
        authRepository: _FakeAuthRepository(hasToken: true),
      );

      await controller.restoreSession();

      expect(controller.isAuthenticated.value, isTrue);
      expect(controller.currentUser.value?.name, user.name);
    },
  );

  test(
    'logout clears local authentication state even if the server fails',
    () async {
      final controller = AuthController(
        authRepository: _FakeAuthRepository(logoutError: StateError('offline')),
      );
      await controller.login(email: 'john@example.com', password: 'password');

      await controller.logout();

      expect(controller.isAuthenticated.value, isFalse);
      expect(controller.currentUser.value, isNull);
    },
  );
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({
    this.hasToken = false,
    this.loginError,
    this.logoutError,
    this.forgotPasswordError,
    this.forgotPasswordCompleter,
  });

  final bool hasToken;
  final Object? loginError;
  final Object? logoutError;
  final Object? forgotPasswordError;
  final Completer<String>? forgotPasswordCompleter;
  int forgotPasswordCalls = 0;

  static const _user = User(id: 1, name: 'John Doe', email: 'john@example.com');

  @override
  Future<User> fetchCurrentUser() async => _user;

  @override
  Future<bool> hasStoredToken() async => hasToken;

  @override
  Future<String> forgotPassword({required String email}) async {
    forgotPasswordCalls++;
    if (forgotPasswordError != null) throw forgotPasswordError!;
    if (forgotPasswordCompleter != null) {
      return forgotPasswordCompleter!.future;
    }
    return 'If an account exists for that email, a password reset link has been sent.';
  }

  @override
  Future<String> resetPassword({
    required String token,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async => 'Password reset successfully.';

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    if (loginError != null) throw loginError!;
    return const AuthSession(accessToken: 'token', user: _user);
  }

  @override
  Future<AuthSession> loginWithGoogle() => login(email: '', password: '');

  @override
  Future<AuthSession> loginWithApple() => login(email: '', password: '');

  @override
  Future<void> logout() async {
    if (logoutError != null) throw logoutError!;
  }
}

class _FakeDeviceTokenManager implements DeviceTokenManager {
  int registrations = 0;
  int removals = 0;
  @override
  Future<void> registerCurrentToken() async => registrations++;
  @override
  Future<void> registerToken(String token) async => registrations++;
  @override
  Future<void> unregisterCurrentToken() async => removals++;
}
