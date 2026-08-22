import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:provider/provider.dart';

import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_scaffold.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => AppScaffold(
    appBar: AppBar(title: const Text('Profile')),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CircleAvatar(
                radius: 44,
                child: Icon(Icons.person, size: 44),
              ),
              const SizedBox(height: 16),
              Observer(
                builder: (_) {
                  final user = context.read<AuthController>().currentUser.value;
                  return Column(
                    children: [
                      Text(
                        user?.name ?? 'User',
                        style: Theme.of(context).textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(user?.email ?? '', textAlign: TextAlign.center),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              const Divider(),
              Observer(
                builder: (_) {
                  final user = context.read<AuthController>().currentUser.value;
                  return Column(
                    children: [
                      _ProfileDetail(label: 'Name', value: user?.name ?? ''),
                      _ProfileDetail(label: 'Email', value: user?.email ?? ''),
                    ],
                  );
                },
              ),
              const Divider(),
              const SizedBox(height: 24),
              AppButton(label: 'Edit Profile', onPressed: () {}),
              const SizedBox(height: 12),
              AppButton(
                label: 'Logout',
                style: AppButtonStyle.secondary,
                onPressed: () => context.read<AuthController>().logout(),
              ),
            ],
          ),
        ),
      ),
    ),
    bottomNavigationBar: _NavigationBar(selectedIndex: 1),
  );
}

class _ProfileDetail extends StatelessWidget {
  const _ProfileDetail({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) =>
      ListTile(title: Text(label), trailing: Text(value));
}

class _NavigationBar extends StatelessWidget {
  const _NavigationBar({required this.selectedIndex});
  final int selectedIndex;
  @override
  Widget build(BuildContext context) => NavigationBar(
    selectedIndex: selectedIndex,
    onDestinationSelected: (index) => context.go(switch (index) {
      0 => '/dashboard',
      1 => '/profile',
      _ => '/settings',
    }),
    destinations: const [
      NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
      NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
      NavigationDestination(
        icon: Icon(Icons.settings_outlined),
        label: 'Settings',
      ),
    ],
  );
}
