import 'package:flutter/material.dart';

import 'app_button.dart';

class AppEmpty extends StatelessWidget {
  const AppEmpty({this.onRefresh, this.message = 'No data found.', super.key});

  final VoidCallback? onRefresh;
  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.inbox_outlined, size: 40),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          if (onRefresh != null) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: 160,
              child: AppButton(label: 'Refresh', onPressed: onRefresh),
            ),
          ],
        ],
      ),
    ),
  );
}
