import 'package:flutter/material.dart';

abstract final class AppTextStyles {
  static TextTheme theme(Brightness brightness) => brightness == Brightness.dark
      ? Typography.material2021().white
      : Typography.material2021().black;
}
