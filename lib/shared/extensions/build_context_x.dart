import 'package:flutter/material.dart';

extension BuildContextX on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => theme.colorScheme;
  TextTheme get textTheme => theme.textTheme;

  /*
  បន្ទាប់មកអាចសរសេរ៖
  context.colors.primary
  context.colors.error
  context.textTheme.titleLarge
  context.textTheme.bodyMedium

  ជំនួស៖
  Theme.of(context).colorScheme.primary
  Theme.of(context).colorScheme.error
  Theme.of(context).textTheme.titleLarge
  Theme.of(context).textTheme.bodyMedium
  */
}
