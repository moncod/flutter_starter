import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/config/app_dependencies.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/controllers/auth_controller.dart';

class StarterApp extends StatelessWidget {
  const StarterApp({required this.dependencies, super.key});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return Provider<AppDependencies>.value(
      value: dependencies,
      child: ChangeNotifierProvider<AuthController>.value(
        value: dependencies.authController,
        child: MaterialApp.router(
          title: dependencies.config.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.system,
          routerConfig: AppRouter.create(dependencies.authController),
        ),
      ),
    );
  }
}
