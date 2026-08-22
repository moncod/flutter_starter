import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../shared/widgets/app_loading.dart';
import '../../../../shared/widgets/app_logo.dart';
import '../controllers/auth_controller.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final auth = context.read<AuthController>();
    await auth.restoreSession();
    if (!mounted) return;
    context.go(auth.isAuthenticated.value ? '/dashboard' : '/login');
  }

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: SafeArea(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppLogo(),
            SizedBox(height: 24),
            Text('Flutter Starter', style: TextStyle(fontSize: 24)),
            SizedBox(height: 32),
            AppLoading(),
          ],
        ),
      ),
    ),
  );
}
