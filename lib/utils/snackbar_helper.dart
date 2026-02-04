import 'package:flutter/material.dart';

enum SnackBarType {
  info,
  success,
  error,
  warning,
}

class SnackBarHelper {
  static void show(
    BuildContext context, {
    required String message,
    required SnackBarType type,
    Duration duration = const Duration(seconds: 4),
    String? actionLabel,
    VoidCallback? onActionPressed,
  }) {
    final colorScheme = _getColorScheme(type);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Container(
          constraints: const BoxConstraints(minHeight: 60),
          child: Row(
            children: [
              Icon(
                _getIcon(type),
                color: colorScheme['iconColor'],
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    color: colorScheme['textColor'],
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (actionLabel != null && onActionPressed != null) ...[
                const SizedBox(width: 8),
                TextButton(
                  onPressed: onActionPressed,
                  child: Text(
                    actionLabel,
                    style: TextStyle(
                      color: colorScheme['textColor'],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        backgroundColor: colorScheme['backgroundColor'],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),
        margin: const EdgeInsets.only(
          left: 12,
          right: 12,
          bottom: 12,
        ),
        duration: duration,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  static void showInfo(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 4),
    String? actionLabel,
    VoidCallback? onActionPressed,
  }) {
    show(
      context,
      message: message,
      type: SnackBarType.info,
      duration: duration,
      actionLabel: actionLabel,
      onActionPressed: onActionPressed,
    );
  }

  static void showSuccess(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 4),
    String? actionLabel,
    VoidCallback? onActionPressed,
  }) {
    show(
      context,
      message: message,
      type: SnackBarType.success,
      duration: duration,
      actionLabel: actionLabel,
      onActionPressed: onActionPressed,
    );
  }

  static void showError(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 4),
    String? actionLabel,
    VoidCallback? onActionPressed,
  }) {
    show(
      context,
      message: message,
      type: SnackBarType.error,
      duration: duration,
      actionLabel: actionLabel,
      onActionPressed: onActionPressed,
    );
  }

  static void showWarning(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 4),
    String? actionLabel,
    VoidCallback? onActionPressed,
  }) {
    show(
      context,
      message: message,
      type: SnackBarType.warning,
      duration: duration,
      actionLabel: actionLabel,
      onActionPressed: onActionPressed,
    );
  }

  static IconData _getIcon(SnackBarType type) {
    switch (type) {
      case SnackBarType.info:
        return Icons.info;
      case SnackBarType.success:
        return Icons.check_circle;
      case SnackBarType.error:
        return Icons.cancel;
      case SnackBarType.warning:
        return Icons.warning;
    }
  }

  static Map<String, Color> _getColorScheme(SnackBarType type) {
    switch (type) {
      case SnackBarType.info:
        return {
          'backgroundColor': const Color(0xFFD6E9FF), // Bleu clair
          'iconColor': const Color(0xFF2196F3), // Bleu
          'textColor': const Color(0xFF1565C0), // Bleu foncé
        };
      case SnackBarType.success:
        return {
          'backgroundColor': const Color(0xFFD4F4DD), // Vert clair
          'iconColor': const Color(0xFF4CAF50), // Vert
          'textColor': const Color(0xFF2E7D32), // Vert foncé
        };
      case SnackBarType.error:
        return {
          'backgroundColor': const Color(0xFFFFDAD6), // Rouge clair
          'iconColor': const Color(0xFFF44336), // Rouge
          'textColor': const Color(0xFFC62828), // Rouge foncé
        };
      case SnackBarType.warning:
        return {
          'backgroundColor': const Color(0xFFFFF4D6), // Jaune clair
          'iconColor': const Color(0xFFFFC107), // Jaune/Orange
          'textColor': const Color(0xFFF57C00), // Orange foncé
        };
    }
  }
}
