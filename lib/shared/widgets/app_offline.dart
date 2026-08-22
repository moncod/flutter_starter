import 'package:flutter/material.dart';

class AppOffline extends StatelessWidget {
  const AppOffline({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.cloud_off_outlined, size: 40),
          SizedBox(height: 12),
          Text("You're offline.", textAlign: TextAlign.center),
          SizedBox(height: 4),
          Text(
            'Some features may be unavailable.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
