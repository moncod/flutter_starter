import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/app_scaffold.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  ThemeMode _themeMode = ThemeMode.system;
  String _language = 'English';
  var _notificationsEnabled = true;

  @override
  Widget build(BuildContext context) => AppScaffold(
    appBar: AppBar(title: const Text('Settings')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SectionTitle(title: 'Appearance'),
        ListTile(
          leading: const Icon(Icons.brightness_6_outlined),
          title: const Text('Theme'),
          trailing: DropdownButton<ThemeMode>(
            value: _themeMode,
            onChanged: (value) =>
                setState(() => _themeMode = value ?? ThemeMode.system),
            items: const [
              DropdownMenuItem(value: ThemeMode.system, child: Text('System')),
              DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
              DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
            ],
          ),
        ),
        _SectionTitle(title: 'Language'),
        ListTile(
          leading: const Icon(Icons.language_outlined),
          title: const Text('Language'),
          trailing: DropdownButton<String>(
            value: _language,
            onChanged: (value) =>
                setState(() => _language = value ?? 'English'),
            items: const [
              DropdownMenuItem(value: 'English', child: Text('English')),
              DropdownMenuItem(value: 'Khmer', child: Text('Khmer')),
            ],
          ),
        ),
        _SectionTitle(title: 'Notifications'),
        SwitchListTile(
          secondary: const Icon(Icons.notifications_outlined),
          title: const Text('Enable Notifications'),
          value: _notificationsEnabled,
          onChanged: (value) => setState(() => _notificationsEnabled = value),
        ),
        _SectionTitle(title: 'Security'),
        ListTile(
          leading: const Icon(Icons.lock_outline),
          title: const Text('Change Password'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {},
        ),
        _SectionTitle(title: 'About'),
        const ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('App Version'),
          trailing: Text('1.0.0'),
        ),
      ],
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: 2,
      onDestinationSelected: (index) => context.go(switch (index) {
        0 => '/dashboard',
        1 => '/profile',
        _ => '/settings',
      }),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          label: 'Profile',
        ),
        NavigationDestination(
          icon: Icon(Icons.settings_outlined),
          label: 'Settings',
        ),
      ],
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 4),
    child: Text(title, style: Theme.of(context).textTheme.titleSmall),
  );
}
