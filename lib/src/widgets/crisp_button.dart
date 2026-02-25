import 'package:flutter/material.dart';

import '../crisp_action_style.dart';
import '../crisp_button_theme.dart';
import '../crisp_dialog_theme.dart';

/// A themed dialog button. Loading state is driven externally by the parent
/// [CrispDialogWidget], which manages the full async lifecycle.
class CrispButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final CrispActionStyle style;
  final bool enabled;
  final bool isLoading;

  const CrispButton({
    super.key,
    required this.label,
    this.onPressed,
    this.style = CrispActionStyle.primary,
    this.enabled = true,
    this.isLoading = false,
  });

  CrispButtonTheme _resolveButtonTheme(CrispDialogTheme dialogTheme) {
    switch (style) {
      case CrispActionStyle.primary:
        return dialogTheme.primaryButtonTheme ?? const CrispButtonTheme();
      case CrispActionStyle.secondary:
        return dialogTheme.secondaryButtonTheme ?? const CrispButtonTheme();
      case CrispActionStyle.destructive:
        return dialogTheme.destructiveButtonTheme ?? const CrispButtonTheme();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dialogTheme = CrispDialogTheme.of(context);
    final buttonTheme = _resolveButtonTheme(dialogTheme);
    final colorScheme = Theme.of(context).colorScheme;

    final Color bg;
    final Color fg;
    switch (style) {
      case CrispActionStyle.primary:
        bg = buttonTheme.backgroundColor ?? colorScheme.primary;
        fg = buttonTheme.foregroundColor ?? colorScheme.onPrimary;
      case CrispActionStyle.secondary:
        bg = buttonTheme.backgroundColor ?? Colors.transparent;
        fg = buttonTheme.foregroundColor ?? colorScheme.primary;
      case CrispActionStyle.destructive:
        bg = buttonTheme.backgroundColor ?? colorScheme.error;
        fg = buttonTheme.foregroundColor ?? colorScheme.onError;
    }

    final isEnabled = enabled && !isLoading;

    final buttonStyle = ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return bg.withValues(alpha: 0.5);
        }
        return bg;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return fg.withValues(alpha: 0.5);
        }
        return fg;
      }),
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: buttonTheme.borderRadius ?? BorderRadius.circular(8),
          side: style == CrispActionStyle.secondary
              ? BorderSide(color: fg.withValues(alpha: isEnabled ? 1.0 : 0.5))
              : BorderSide.none,
        ),
      ),
      padding: WidgetStateProperty.all(
        buttonTheme.padding ??
            const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
      textStyle: WidgetStateProperty.all(
        buttonTheme.textStyle ??
            const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      elevation: WidgetStateProperty.all(0),
    );

    final child = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(fg),
            ),
          )
        : Text(label);

    return ElevatedButton(
      onPressed: isEnabled ? onPressed : null,
      style: buttonStyle,
      child: child,
    );
  }
}
