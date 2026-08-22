import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({this.size = 72, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Flutter Starter logo',
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(size * .28),
      ),
      child: Icon(
        Icons.flutter_dash_rounded,
        size: size * .58,
        color: Theme.of(context).colorScheme.onPrimaryContainer,
      ),
    ),
  );
}
