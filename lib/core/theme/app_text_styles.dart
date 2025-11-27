import 'package:flutter/material.dart';

class AppTextStyles {
  static TextStyle body(BuildContext context) {
    return Theme.of(context).textTheme.bodyLarge ?? const TextStyle();
  }

  static TextStyle bodyMuted(BuildContext context) {
    return Theme.of(context).textTheme.bodySmall ?? const TextStyle();
  }

  static TextStyle title(BuildContext context) {
    return Theme.of(context).textTheme.titleMedium ?? const TextStyle();
  }

  static TextStyle caption(BuildContext context) {
    return Theme.of(context).textTheme.bodySmall ?? const TextStyle();
  }
}
