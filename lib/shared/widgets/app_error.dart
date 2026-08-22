import 'package:flutter/material.dart';

import 'app_button.dart';

class AppError extends StatelessWidget {
  const AppError({
    this.onRetry,
    this.message = 'Something went wrong.',
    super.key,
  });

  final VoidCallback? onRetry;
  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 40),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: 160,
              child: AppButton(label: 'Retry', onPressed: onRetry),
            ),
          ],
        ],
      ),
    ),
  );
}
