import 'package:flutter/material.dart';
import 'package:career_pathway/utils/app_fonts.dart';
import '../utils/error_messages.dart';

/// A reusable error dialog widget that displays user-friendly error messages
class ErrorDialog extends StatelessWidget {
  final String? error;
  final String? title;
  final VoidCallback? onRetry;

  const ErrorDialog({
    super.key,
    this.error,
    this.title,
    this.onRetry,
  });

  /// Shows an error dialog with user-friendly error message
  static Future<void> show(
    BuildContext context, {
    String? error,
    String? title,
    VoidCallback? onRetry,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => ErrorDialog(
        error: error,
        title: title,
        onRetry: onRetry,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    final errorTitle = title ?? ErrorMessages.getErrorTitle(error);
    final userFriendlyMessage = ErrorMessages.getUserFriendlyMessage(error);

    return AlertDialog(
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: Colors.red,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              errorTitle,
              style: AppFonts.outfit(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : const Color(0xFF1E293B),
              ),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Text(
          userFriendlyMessage,
          style: AppFonts.inter(
            fontSize: 15,
            color: isDark ? Colors.white70 : const Color(0xFF64748B),
            height: 1.5,
          ),
        ),
      ),
      actions: [
        if (onRetry != null)
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              onRetry?.call();
            },
            child: Text(
              'Retry',
              style: AppFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF6C63FF),
              ),
            ),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'OK',
            style: AppFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF6C63FF),
            ),
          ),
        ),
      ],
    );
  }
}

