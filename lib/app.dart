import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/config/app_dependencies.dart';
import 'core/notifications/notification_route_resolver.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/controllers/auth_controller.dart';
import 'features/notifications/presentation/controllers/notification_controller.dart';

class StarterApp extends StatefulWidget {
  const StarterApp({required this.dependencies, super.key});

  final AppDependencies dependencies;

  @override
  State<StarterApp> createState() => _StarterAppState();
}

class _StarterAppState extends State<StarterApp> with WidgetsBindingObserver {
  late final GoRouter _router;
  final List<StreamSubscription<Object?>> _subscriptions = [];
  String? _pendingRoute;

  AppDependencies get dependencies => widget.dependencies;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _router = AppRouter.create(dependencies.authController);
    dependencies.authController.addListener(_onAuthenticationChanged);
    _subscriptions.add(
      dependencies.notificationService.notificationTaps.listen(_handleTap),
    );
    _subscriptions.add(
      dependencies.notificationService.foregroundMessages.listen((_) {
        if (dependencies.authController.isAuthenticated.value) {
          dependencies.notificationController.onPushReceived();
        }
      }),
    );
    _subscriptions.add(
      dependencies.notificationService.tokenRefreshes.listen((token) {
        if (dependencies.authController.isAuthenticated.value) {
          dependencies.deviceTokenManager
              .registerToken(token)
              .catchError((_) {});
        }
      }),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final initial = dependencies.notificationService.takeInitialTap();
      if (initial != null) _handleTap(initial);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        dependencies.authController.isAuthenticated.value) {
      dependencies.notificationController.loadUnreadCount();
    }
  }

  void _handleTap(Map<String, dynamic> payload) {
    final notificationId = payload['notification_id'];
    if (notificationId is String) {
      dependencies.notificationController.markAsReadById(notificationId);
    }
    final route = NotificationRouteResolver.resolve(payload['route']);
    if (!dependencies.authController.isAuthenticated.value) {
      _pendingRoute = route;
      _router.go('/login');
      return;
    }
    _router.push(route);
  }

  void _onAuthenticationChanged() {
    if (!dependencies.authController.isAuthenticated.value) return;
    dependencies.notificationController.loadUnreadCount();
    final route = _pendingRoute;
    if (route != null) {
      _pendingRoute = null;
      _router.go(route);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    dependencies.authController.removeListener(_onAuthenticationChanged);
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AppDependencies>.value(value: dependencies),
        ChangeNotifierProvider<AuthController>.value(
          value: dependencies.authController,
        ),
        ChangeNotifierProvider<NotificationController>.value(
          value: dependencies.notificationController,
        ),
      ],
      child: MaterialApp.router(
        title: dependencies.config.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        routerConfig: _router,
      ),
    );
  }
}
