import 'package:flutter/material.dart';

/// Small UI/navigation helpers — keep screens readable.
extension BuildContextExtensions on BuildContext {
  ThemeData get theme => Theme.of(this);

  ColorScheme get colorScheme => theme.colorScheme;

  TextTheme get textTheme => theme.textTheme;

  MediaQueryData get mediaQuery => MediaQuery.of(this);

  double get screenWidth => mediaQuery.size.width;

  double get screenHeight => mediaQuery.size.height;

  void showSnack(String message) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

extension StringExtensions on String {
  String get trimmed => trim();

  bool get isBlank => trim().isEmpty;

  bool get isNotBlank => trim().isNotEmpty;
}
