import 'package:flutter/material.dart';

/// The one way the app shows snackbars.
///
/// Always replaces the current snackbar instead of queueing: if two saves
/// fail in a row, the student should see the latest problem immediately,
/// not wait out a stale message first.
abstract final class AppSnackBar {
  static void show(
    BuildContext context, {
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 4),
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: duration,
          // Without this, an action snackbar stays until tapped (Material 3).
          persist: false,
          action: actionLabel == null || onAction == null
              ? null
              : SnackBarAction(label: actionLabel, onPressed: onAction),
        ),
      );
  }
}
