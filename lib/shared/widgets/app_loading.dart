import 'package:flutter/material.dart';

class AppLoading extends StatelessWidget {
  const AppLoading({this.message = 'Loading...', super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator(),
        const SizedBox(height: 16),
        Text(message),
      ],
    ),
  );
}
