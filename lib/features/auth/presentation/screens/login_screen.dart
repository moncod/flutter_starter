import 'package:flutter/material.dart';
import 'dart:io';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_logo.dart';
import '../../../../shared/widgets/app_password_field.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../controllers/auth_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  // var _rememberMe = false;
  String? _lastAlertedError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final isAuthenticated = await context.read<AuthController>().login(
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (mounted && isAuthenticated) context.go('/dashboard');
  }

  Future<void> _socialLogin(Future<bool> Function() login) async {
    final isAuthenticated = await login();
    if (mounted && isAuthenticated) context.go('/dashboard');
  }

  void _showAuthenticationError(String message) {
    if (_lastAlertedError == message) return;
    _lastAlertedError = message;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: constraints.maxWidth > 600 ? 420 : double.infinity,
              ),
              child: Form(
                key: _formKey,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: AppLogo()),
                      const SizedBox(height: 24),
                      Text(
                        'Welcome Back',
                        style: Theme.of(context).textTheme.headlineMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      Observer(
                        builder: (_) {
                          final errors = context
                              .read<AuthController>()
                              .validationErrors;
                          return Column(
                            children: [
                              AppTextField(
                                label: 'Email',
                                hint: 'you@example.com',
                                controller: _emailController,
                                prefixIcon: const Icon(Icons.email_outlined),
                                keyboardType: TextInputType.emailAddress,
                                autofillHints: const [AutofillHints.email],
                                errorText: errors['email'],
                                validator: (value) =>
                                    value == null || value.trim().isEmpty
                                    ? 'Enter your email address.'
                                    : null,
                              ),
                              const SizedBox(height: 16),
                              AppPasswordField(
                                controller: _passwordController,
                                errorText: errors['password'],
                                validator: (value) =>
                                    value == null || value.isEmpty
                                    ? 'Enter your password.'
                                    : null,
                              ),
                            ],
                          );
                        },
                      ),
                      // CheckboxListTile(
                      //   contentPadding: EdgeInsets.zero,
                      //   value: _rememberMe,
                      //   title: const Text('Remember me'),
                      //   controlAffinity: ListTileControlAffinity.leading,
                      //   onChanged: (value) =>
                      //       setState(() => _rememberMe = value ?? false),
                      // ),
                      const SizedBox(height: 32),
                      Observer(
                        builder: (_) {
                          final controller = context.read<AuthController>();
                          final error = controller.errorMessage.value;
                          if (error == null) {
                            _lastAlertedError = null;
                          } else {
                            _showAuthenticationError(error);
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (error != null) ...[
                                Text(
                                  error,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                              AppButton(
                                label: 'Login',
                                onPressed: _submit,
                                isLoading: controller.isLoading.value,
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => context.go('/forgot-password'),
                        child: const Text('Forgot Password?'),
                      ),
                      const SizedBox(height: 16),
                      const Row(
                        children: [
                          Expanded(child: Divider()),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: Text('OR'),
                          ),
                          Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Observer(
                        builder: (_) {
                          final controller = context.read<AuthController>();
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AppButton(
                                label: 'Continue with Google',
                                style: AppButtonStyle.secondary,
                                onPressed: () =>
                                    _socialLogin(controller.loginWithGoogle),
                                isLoading: controller.isLoading.value,
                              ),
                              if (Platform.isIOS || Platform.isMacOS) ...[
                                const SizedBox(height: 12),
                                AppButton(
                                  label: 'Continue with Apple',
                                  style: AppButtonStyle.secondary,
                                  onPressed: () =>
                                      _socialLogin(controller.loginWithApple),
                                  isLoading: controller.isLoading.value,
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
