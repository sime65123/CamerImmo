import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/error_messages.dart';

enum SnackType { success, error, warning, info }

/// Messages éphémères homogènes : `context.showSuccess('Enregistré')`,
/// `context.showError(e)` (exception traduite en français), etc.
///
/// Sans effet si le contexte n'est plus monté (appel après un `await`).
extension AppSnackBarX on BuildContext {
  void showSnack(
    String message, {
    SnackType type = SnackType.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
  }) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(this);
    if (messenger == null) return;

    final (Color bg, IconData icon) = switch (type) {
      SnackType.success => (AppColors.primaryDark, Icons.check_circle_rounded),
      SnackType.error => (const Color(0xFFDC2626), Icons.error_rounded),
      SnackType.warning => (const Color(0xFFB45309), Icons.warning_amber_rounded),
      SnackType.info => (AppColors.inverseSurface, Icons.info_rounded),
    };

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    fontFamily: AppText.font,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: bg,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          duration: duration ??
              (type == SnackType.error
                  ? const Duration(seconds: 4)
                  : const Duration(seconds: 3)),
          action: actionLabel == null
              ? null
              : SnackBarAction(
                  label: actionLabel,
                  textColor: Colors.white,
                  onPressed: onAction ?? () {},
                ),
        ),
      );
  }

  void showSuccess(String message) =>
      showSnack(message, type: SnackType.success);

  void showInfo(String message) => showSnack(message, type: SnackType.info);

  void showWarning(String message) =>
      showSnack(message, type: SnackType.warning);

  /// Accepte un message ou directement l'exception (traduite par
  /// [friendlyError], jamais affichée brute).
  void showError(Object messageOrError, {String? fallback}) => showSnack(
        messageOrError is String
            ? messageOrError
            : friendlyError(messageOrError, fallback: fallback),
        type: SnackType.error,
      );
}
