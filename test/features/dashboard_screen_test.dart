import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:flutter_starter/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:flutter_starter/features/auth/domain/entities/auth_session.dart';
import 'package:flutter_starter/features/auth/domain/entities/user.dart';
import 'package:flutter_starter/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_starter/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_starter/features/notifications/domain/entities/app_notification.dart';
import 'package:flutter_starter/features/notifications/domain/entities/notification_page.dart';
import 'package:flutter_starter/features/notifications/domain/repositories/notification_repository.dart';
import 'package:flutter_starter/features/notifications/presentation/controllers/notification_controller.dart';

void main() {
  testWidgets('dashboard presents its placeholder content', (tester) async {
    final controller = AuthController(authRepository: _TestAuthRepository());
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: controller),
          ChangeNotifierProvider(
            create: (_) => NotificationController(_NotificationRepository()),
          ),
        ],
        child: const MaterialApp(home: DashboardScreen()),
      ),
    );

    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Item 01'), findsOneWidget);
  });
}

class _NotificationRepository implements NotificationRepository {
  @override
  Future<NotificationPage> getNotifications({
    int page = 1,
    int perPage = 20,
  }) async => const NotificationPage(
    items: [],
    currentPage: 1,
    lastPage: 1,
    perPage: 20,
    total: 0,
  );
  @override
  Future<int> getUnreadCount() async => 0;
  @override
  Future<AppNotification> markAsRead(String id) => throw UnimplementedError();
  @override
  Future<void> markAllAsRead() async {}
  @override
  Future<void> registerDeviceToken({
    required String token,
    required String platform,
    String? deviceName,
  }) async {}
  @override
  Future<void> removeDeviceToken(String token) async {}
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
