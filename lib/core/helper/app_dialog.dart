import 'package:flutter/material.dart';

class AppDialog {
  AppDialog._();

  static Future<void> info(
      BuildContext context, {
        required String title,
        required String message,
      }) {
    return _show(
      context,
      title: title,
      message: message,
      icon: Icons.info_outline,
    );
  }

  static Future<void> success(
      BuildContext context, {
        required String title,
        required String message,
      }) {
    return _show(
      context,
      title: title,
      message: message,
      icon: Icons.check_circle_outline,
    );
  }

  static Future<void> warning(
      BuildContext context, {
        required String title,
        required String message,
      }) {
    return _show(
      context,
      title: title,
      message: message,
      icon: Icons.warning_amber_rounded,
    );
  }

  static Future<void> error(
      BuildContext context, {
        required String title,
        required String message,
      }) {
    return _show(
      context,
      title: title,
      message: message,
      icon: Icons.error_outline,
    );
  }

  static Future<bool> confirm(
      BuildContext context, {
        required String title,
        required String message,
        String confirmText = 'Yes',
        String cancelText = 'No',
      }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(cancelText),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(confirmText),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  static Future<void> _show(
      BuildContext context, {
        required String title,
        required String message,
        required IconData icon,
      }) {
    return showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(icon),
              const SizedBox(width: 8),
              Expanded(child: Text(title)),
            ],
          ),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}

class LoadingDialog {
  static void show(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('Please wait...'),
            ],
          ),
        );
      },
    );
  }

  static void hide(BuildContext context) {
    Navigator.of(context).pop();
  }
}