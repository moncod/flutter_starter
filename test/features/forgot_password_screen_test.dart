import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_starter/features/auth/domain/entities/auth_session.dart';
import 'package:flutter_starter/features/auth/domain/entities/user.dart';
import 'package:flutter_starter/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_starter/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_starter/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:provider/provider.dart';

void main() {
  late _FakeAuthRepository repository;
  late AuthController controller;

  setUp(() => repository = _FakeAuthRepository());

  Widget subject() {
    controller = AuthController(authRepository: repository);
    return ChangeNotifierProvider<AuthController>.value(
      value: controller,
      child: const MaterialApp(home: ForgotPasswordScreen()),
    );
  }

  testWidgets('renders the existing forgot password content', (tester) async {
    await tester.pumpWidget(subject());

    expect(find.text('Forgot Password?'), findsOneWidget);
    expect(find.text('Send Reset Link'), findsOneWidget);
    expect(find.text('Back to Login'), findsOneWidget);
  });

  testWidgets('validates empty and malformed email without an API call', (
    tester,
  ) async {
    await tester.pumpWidget(subject());

    await tester.tap(find.text('Send Reset Link'));
    await tester.pump();
    expect(find.text('Enter your email address.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'invalid-email');
    await tester.tap(find.text('Send Reset Link'));
    await tester.pump();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(repository.calls, 0);
  });

  testWidgets('submits a valid email and shows confirmation', (tester) async {
    await tester.pumpWidget(subject());
    await tester.enterText(find.byType(TextFormField), ' john@example.com ');

    await tester.tap(find.text('Send Reset Link'));
    await tester.pump();
    await tester.pump();

    expect(repository.email, 'john@example.com');
    expect(find.textContaining('account exists'), findsOneWidget);
    expect(find.text('Resend link in 01:00'), findsOneWidget);
    controller.dispose();
  });

  testWidgets('cooldown disables calls and later enables resend', (
    tester,
  ) async {
    await tester.pumpWidget(subject());
    await tester.enterText(find.byType(TextFormField), 'john@example.com');
    await tester.tap(find.text('Send Reset Link'));
    await tester.pump();
    await tester.pump();

    await tester.tap(find.text('Resend link in 01:00'));
    await tester.pump();
    expect(repository.calls, 1);

    await tester.pump(const Duration(seconds: 60));
    expect(find.text('Resend link'), findsOneWidget);
    await tester.tap(find.text('Resend link'));
    await tester.pump();
    await tester.pump();
    expect(repository.calls, 2);
    controller.dispose();
  });
}

class _FakeAuthRepository implements AuthRepository {
  int calls = 0;
  String? email;

  @override
  Future<String> forgotPassword({required String email}) async {
    calls++;
    this.email = email;
    return 'If an account exists for that email, a password reset link has been sent.';
  }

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
