import 'package:flutter/material.dart';

class AppSnackBar {
  AppSnackBar._();

  static void success(BuildContext context, String message) {
    _show(
      context,
      message,
      Colors.green,
      Icons.check_circle,
    );
  }

  static void error(BuildContext context, String message) {
    _show(
      context,
      message,
      Colors.red,
      Icons.error,
    );
  }

  static void warning(BuildContext context, String message) {
    _show(
      context,
      message,
      Colors.orange,
      Icons.warning,
    );
  }

  static void info(BuildContext context, String message) {
    _show(
      context,
      message,
      Colors.blue,
      Icons.info,
    );
  }

  static void _show(
      BuildContext context,
      String message,
      Color backgroundColor,
      IconData icon,
      ) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: backgroundColor,
          content: Row(
            children: [
              Icon(icon, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
  }
}