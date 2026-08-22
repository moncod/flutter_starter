import 'package:flutter/material.dart';

class AppPlaceholder extends StatelessWidget {
  const AppPlaceholder({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Center(child: Text(message));
}
