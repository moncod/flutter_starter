import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_starter/core/router/app_router.dart';
import 'package:flutter_starter/features/auth/domain/entities/auth_session.dart';
import 'package:flutter_starter/features/auth/domain/entities/user.dart';
import 'package:flutter_starter/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_starter/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_starter/features/notifications/domain/entities/app_notification.dart';
import 'package:flutter_starter/features/notifications/domain/entities/notification_page.dart';
import 'package:flutter_starter/features/notifications/domain/repositories/notification_repository.dart';
import 'package:flutter_starter/features/notifications/presentation/controllers/notification_controller.dart';
import 'package:mobx/mobx.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('dashboard bell pushes notifications and system back returns', (
    tester,
  ) async {
    final harness = _Harness();
    await tester.pumpWidget(harness.widget);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Dashboard'), findsOneWidget);
  });

  testWidgets('root notification route AppBar back falls back to dashboard', (
    tester,
  ) async {
    final harness = _Harness(initialLocation: '/notifications');
    await tester.pumpWidget(harness.widget);
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Dashboard'), findsOneWidget);
  });
}

class _Harness {
  _Harness({String initialLocation = '/dashboard'}) {
    runInAction(() => auth.isAuthenticated.value = true);
    router.go(initialLocation);
  }

  final auth = AuthController(authRepository: _AuthRepository());
  late final router = AppRouter.create(auth);
  final notifications = NotificationController(_NotificationRepository());

  late final widget = MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthController>.value(value: auth),
      ChangeNotifierProvider<NotificationController>.value(
        value: notifications,
      ),
    ],
    child: MaterialApp.router(routerConfig: router),
  );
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

class _AuthRepository implements AuthRepository {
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
  Future<void> logout() async {}
}
