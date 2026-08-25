import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_starter/core/errors/app_error.dart';
import 'package:flutter_starter/features/auth/domain/entities/auth_session.dart';
import 'package:flutter_starter/features/auth/domain/entities/user.dart';
import 'package:flutter_starter/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_starter/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_starter/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

void main() {
  late _ResetRepository repository;

  setUp(() => repository = _ResetRepository());

  Widget subject({
    String? token = 'token',
    String? email = 'user+tag@example.com',
  }) {
    final controller = AuthController(authRepository: repository);
    final router = GoRouter(
      initialLocation:
          '/reset-password?token=${Uri.encodeQueryComponent(token ?? '')}&email=${Uri.encodeQueryComponent(email ?? '')}',
      routes: [
        GoRoute(
          path: '/reset-password',
          builder: (_, state) => ResetPasswordScreen(
            token: token == null ? null : state.uri.queryParameters['token'],
            email: email == null ? null : state.uri.queryParameters['email'],
          ),
        ),
        GoRoute(
          path: '/login',
          builder: (_, _) => const Scaffold(body: Text('Login')),
        ),
        GoRoute(
          path: '/forgot-password',
          builder: (_, _) => const Scaffold(body: Text('Forgot')),
        ),
      ],
    );
    return ChangeNotifierProvider<AuthController>.value(
      value: controller,
      child: MaterialApp.router(routerConfig: router),
    );
  }

  testWidgets('parses an encoded email and renders the reset form', (
    tester,
  ) async {
    await tester.pumpWidget(subject());
    await tester.pumpAndSettle();

    expect(find.text('Reset Password'), findsWidgets);
    expect(find.text('New Password'), findsOneWidget);
    expect(find.text('Confirm Password'), findsOneWidget);
  });

  testWidgets('shows a safe invalid state when link data is missing', (
    tester,
  ) async {
    await tester.pumpWidget(subject(token: null));
    await tester.pumpAndSettle();

    expect(find.text('This password reset link is invalid.'), findsOneWidget);
    expect(find.text('Request New Reset Link'), findsOneWidget);
  });

  testWidgets('validates required, minimum length, and matching passwords', (
    tester,
  ) async {
    await tester.pumpWidget(subject());
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Reset Password'));
    await tester.pump();
    expect(find.text('Enter a new password.'), findsOneWidget);
    expect(find.text('Confirm your new password.'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'short');
    await tester.enterText(fields.at(1), 'different');
    await tester.tap(find.widgetWithText(FilledButton, 'Reset Password'));
    await tester.pump();
    expect(find.text('Use at least 8 characters.'), findsOneWidget);
    expect(find.text('Passwords do not match.'), findsOneWidget);
    expect(repository.calls, 0);
  });

  testWidgets('submits link data and navigates to login on success', (
    tester,
  ) async {
    await tester.pumpWidget(subject());
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'new-password');
    await tester.enterText(fields.at(1), 'new-password');

    await tester.tap(find.widgetWithText(FilledButton, 'Reset Password'));
    await tester.pumpAndSettle();

    expect(repository.email, 'user+tag@example.com');
    expect(repository.password, 'new-password');
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('shows request-new-link action for an invalid token response', (
    tester,
  ) async {
    repository.error = const AppError(
      AppErrorType.validation,
      'This password reset link is invalid or has expired.',
      statusCode: 422,
    );
    await tester.pumpWidget(subject());
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'new-password');
    await tester.enterText(fields.at(1), 'new-password');

    await tester.tap(find.widgetWithText(FilledButton, 'Reset Password'));
    await tester.pumpAndSettle();

    expect(find.text('Request New Reset Link'), findsOneWidget);
  });
}

class _ResetRepository implements AuthRepository {
  int calls = 0;
  String? email;
  String? password;
  Object? error;

  @override
  Future<String> resetPassword({
    required String token,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    calls++;
    this.email = email;
    this.password = password;
    if (error != null) throw error!;
    return 'Password reset successfully.';
  }

  @override
  Future<String> forgotPassword({required String email}) =>
      throw UnimplementedError();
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
