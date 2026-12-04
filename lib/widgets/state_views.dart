import 'package:flutter/material.dart';

import '../core/api_error.dart';
import '../core/theme.dart';

class AppStateView extends StatelessWidget {
  const AppStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  factory AppStateView.fromError(AppError error, {VoidCallback? onRetry}) {
    final icon = switch (error.kind) {
      ApiErrorKind.offline => Icons.wifi_off_rounded,
      ApiErrorKind.timeout => Icons.hourglass_bottom_rounded,
      ApiErrorKind.unauthorized => Icons.lock_outline_rounded,
      ApiErrorKind.conflict => Icons.inventory_2_outlined,
      _ => Icons.cloud_off_rounded,
    };
    return AppStateView(
      icon: icon,
      title: error.title,
      message: error.message,
      actionLabel: error.isRetryable && onRetry != null ? 'Try again' : null,
      onAction: onRetry,
    );
  }

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 56,
              width: 56,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: MoonLitTheme.border),
              ),
              child: Icon(icon, size: 26, color: MoonLitTheme.ink),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: MoonLitTheme.muted, height: 1.5),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: MoonLitTheme.obsidian,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AppFeedback {
  static void show(
    BuildContext context,
    String message, {
    bool isError = false,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError ? const Color(0xFFB91C1C) : MoonLitTheme.obsidian,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          action: actionLabel != null && onAction != null
              ? SnackBarAction(
                  label: actionLabel,
                  textColor: MoonLitTheme.glowAmber,
                  onPressed: onAction,
                )
              : null,
        ),
      );
  }
}
