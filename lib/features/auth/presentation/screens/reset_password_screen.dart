import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_password_field.dart';
import '../controllers/auth_controller.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({
    required this.token,
    required this.email,
    super.key,
  });

  final String? token;
  final String? email;

  bool get hasValidLink =>
      token != null && token!.isNotEmpty && email != null && email!.isNotEmpty;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Enter a new password.';
    if (value.length < 8) return 'Use at least 8 characters.';
    return null;
  }

  String? _validateConfirmation(String? value) {
    if (value == null || value.isEmpty) return 'Confirm your new password.';
    if (value != _passwordController.text) return 'Passwords do not match.';
    return null;
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final controller = context.read<AuthController>();
    final succeeded = await controller.resetPassword(
      token: widget.token!,
      email: widget.email!,
      password: _passwordController.text,
      passwordConfirmation: _confirmationController.text,
    );
    if (!mounted || !succeeded) return;
    _passwordController.clear();
    _confirmationController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Your password has been reset successfully. Please sign in with your new password.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: widget.hasValidLink
              ? _buildForm(context)
              : _buildInvalidLink(context),
        ),
      ),
    ),
  );

  Widget _buildInvalidLink(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'Invalid Reset Link',
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      const SizedBox(height: 8),
      const Text('This password reset link is invalid.'),
      const SizedBox(height: 24),
      AppButton(
        label: 'Request New Reset Link',
        onPressed: () => context.go('/forgot-password'),
      ),
      TextButton(
        onPressed: () => context.go('/login'),
        child: const Text('Back to Login'),
      ),
    ],
  );

  Widget _buildForm(BuildContext context) => Form(
    key: _formKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Reset Password',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        const Text('Enter your new password.'),
        const SizedBox(height: 24),
        Observer(
          builder: (_) {
            final errors = context.read<AuthController>().validationErrors;
            return Column(
              children: [
                AppPasswordField(
                  label: 'New Password',
                  controller: _passwordController,
                  validator: _validatePassword,
                  errorText: errors['password'],
                ),
                const SizedBox(height: 16),
                AppPasswordField(
                  label: 'Confirm Password',
                  controller: _confirmationController,
                  validator: _validateConfirmation,
                  errorText: errors['password_confirmation'],
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        Observer(
          builder: (_) {
            final controller = context.read<AuthController>();
            final error = controller.errorMessage.value;
            final invalidToken =
                error == 'This password reset link is invalid or has expired.';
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
                if (invalidToken) ...[
                  AppButton(
                    label: 'Request New Reset Link',
                    style: AppButtonStyle.secondary,
                    onPressed: () => context.go('/forgot-password'),
                  ),
                  const SizedBox(height: 12),
                ],
                AppButton(
                  label: 'Reset Password',
                  onPressed: _submit,
                  isLoading: controller.isLoading.value,
                ),
              ],
            );
          },
        ),
        TextButton(
          onPressed: () => context.go('/login'),
          child: const Text('Back to Login'),
        ),
      ],
    ),
  );
}
