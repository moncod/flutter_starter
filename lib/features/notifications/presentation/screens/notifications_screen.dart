import 'package:flutter/material.dart';

import '../../../../shared/widgets/app_scaffold.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) => AppScaffold(
    appBar: AppBar(title: const Text('Notifications')),
    body: ListView(
      children: const [
        ListTile(
          leading: Icon(Icons.circle, size: 12),
          title: Text('New notification'),
          subtitle: Text('Something happened.'),
        ),
        Divider(height: 1),
        ListTile(
          leading: Icon(Icons.circle_outlined, size: 12),
          title: Text('Previous notification'),
          subtitle: Text('Another event happened.'),
        ),
      ],
    ),
  );
}
