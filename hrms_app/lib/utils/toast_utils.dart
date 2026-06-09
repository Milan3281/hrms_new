import 'package:flutter/material.dart';

class ToastUtils {
  // Use a global key to show snackbars without context if needed
  static final GlobalKey<ScaffoldMessengerState> messengerKey = GlobalKey<ScaffoldMessengerState>();

  static void showSuccess(String message) {
    _showSnackBar(message, Colors.green);
  }

  static void showError(String message) {
    _showSnackBar(message, Colors.red);
  }

  static void showWarning(String message) {
    _showSnackBar(message, Colors.orange);
  }

  static void showInfo(String message) {
    _showSnackBar(message, Colors.blue);
  }

  static void _showSnackBar(String message, Color color) {
    if (messengerKey.currentState != null) {
      messengerKey.currentState!.showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      debugPrint('Toast: $message');
    }
  }
}
