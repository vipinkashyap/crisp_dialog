import 'dart:async';

import 'package:flutter/material.dart';

import 'animations/crisp_transition.dart';
import 'crisp_action_style.dart';
import 'crisp_dialog_action.dart';
import 'crisp_dialog_theme.dart';
import 'crisp_dialog_widget.dart';

/// Production-grade Flutter dialogs with async-aware buttons, design-system
/// theming, and a composable API.
///
/// Each dialog type is a static factory method. Buttons that return a [Future]
/// automatically show loading / error states.
///
/// ```dart
/// await CrispDialog.confirm(
///   context: context,
///   title: 'Delete Record',
///   description: 'This cannot be undone.',
///   onConfirm: () async {
///     await api.deleteRecord(id);
///   },
/// );
/// ```
class CrispDialog {
  CrispDialog._(); // prevent instantiation

  // ---------------------------------------------------------------------------
  // Confirm
  // ---------------------------------------------------------------------------

  /// Two-button dialog for confirm / cancel flows.
  ///
  /// [onConfirm] may return a [Future] — the dialog handles loading and
  /// inline error display automatically.
  static Future<void> confirm({
    required BuildContext context,
    required String title,
    String? description,
    Widget? body,
    Widget? header,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
    FutureOr<void> Function()? onConfirm,
    FutureOr<void> Function()? onCancel,
    bool dismissOnTouchOutside = true,
    bool dismissOnBackKey = true,
    CrispDialogTheme? theme,
  }) {
    return _show(
      context: context,
      title: title,
      description: description,
      body: body,
      header: header,
      actions: [
        CrispDialogAction(
          label: confirmText,
          onPressed: onConfirm,
          style: CrispActionStyle.primary,
        ),
        CrispDialogAction(
          label: cancelText,
          onPressed: onCancel,
          style: CrispActionStyle.secondary,
        ),
      ],
      dismissOnTouchOutside: dismissOnTouchOutside,
      dismissOnBackKey: dismissOnBackKey,
      theme: theme,
    );
  }

  // ---------------------------------------------------------------------------
  // Info
  // ---------------------------------------------------------------------------

  /// Single OK button informational dialog.
  static Future<void> info({
    required BuildContext context,
    required String title,
    String? description,
    Widget? body,
    Widget? header,
    String buttonText = 'OK',
    FutureOr<void> Function()? onDismiss,
    bool dismissOnTouchOutside = true,
    bool dismissOnBackKey = true,
    CrispDialogTheme? theme,
  }) {
    return _show(
      context: context,
      title: title,
      description: description,
      body: body,
      header: header ?? _defaultIcon(Icons.info_outline, Colors.blue),
      actions: [
        CrispDialogAction(
          label: buttonText,
          onPressed: onDismiss,
          style: CrispActionStyle.primary,
        ),
      ],
      dismissOnTouchOutside: dismissOnTouchOutside,
      dismissOnBackKey: dismissOnBackKey,
      theme: theme,
    );
  }

  // ---------------------------------------------------------------------------
  // Warning
  // ---------------------------------------------------------------------------

  /// Warning dialog with confirm / cancel and warning-colored styling.
  static Future<void> warning({
    required BuildContext context,
    required String title,
    String? description,
    Widget? body,
    Widget? header,
    String confirmText = 'Continue',
    String cancelText = 'Cancel',
    FutureOr<void> Function()? onConfirm,
    FutureOr<void> Function()? onCancel,
    bool dismissOnTouchOutside = true,
    bool dismissOnBackKey = true,
    CrispDialogTheme? theme,
  }) {
    return _show(
      context: context,
      title: title,
      description: description,
      body: body,
      header: header ?? _defaultIcon(Icons.warning_amber_rounded, Colors.orange),
      actions: [
        CrispDialogAction(
          label: confirmText,
          onPressed: onConfirm,
          style: CrispActionStyle.destructive,
        ),
        CrispDialogAction(
          label: cancelText,
          onPressed: onCancel,
          style: CrispActionStyle.secondary,
        ),
      ],
      dismissOnTouchOutside: dismissOnTouchOutside,
      dismissOnBackKey: dismissOnBackKey,
      theme: theme,
    );
  }

  // ---------------------------------------------------------------------------
  // Error
  // ---------------------------------------------------------------------------

  /// Error dialog with a single dismiss button.
  static Future<void> error({
    required BuildContext context,
    required String title,
    String? description,
    Widget? body,
    Widget? header,
    String buttonText = 'Dismiss',
    FutureOr<void> Function()? onDismiss,
    bool dismissOnTouchOutside = true,
    bool dismissOnBackKey = true,
    CrispDialogTheme? theme,
  }) {
    return _show(
      context: context,
      title: title,
      description: description,
      body: body,
      header: header ?? _defaultIcon(Icons.error_outline, Colors.red),
      actions: [
        CrispDialogAction(
          label: buttonText,
          onPressed: onDismiss,
          style: CrispActionStyle.primary,
        ),
      ],
      dismissOnTouchOutside: dismissOnTouchOutside,
      dismissOnBackKey: dismissOnBackKey,
      theme: theme,
    );
  }

  // ---------------------------------------------------------------------------
  // Success
  // ---------------------------------------------------------------------------

  /// Success dialog — auto-dismisses after [autoDismiss] or shows a button.
  static Future<void> success({
    required BuildContext context,
    required String title,
    String? description,
    Widget? body,
    Widget? header,
    String buttonText = 'OK',
    Duration? autoDismiss,
    FutureOr<void> Function()? onDismiss,
    bool dismissOnTouchOutside = true,
    bool dismissOnBackKey = true,
    CrispDialogTheme? theme,
  }) {
    return _show(
      context: context,
      title: title,
      description: description,
      body: body,
      header: header ?? _defaultIcon(Icons.check_circle_outline, Colors.green),
      actions: autoDismiss == null
          ? [
              CrispDialogAction(
                label: buttonText,
                onPressed: onDismiss,
                style: CrispActionStyle.primary,
              ),
            ]
          : [],
      dismissOnTouchOutside: dismissOnTouchOutside,
      dismissOnBackKey: dismissOnBackKey,
      theme: theme,
      autoDismiss: autoDismiss,
    );
  }

  // ---------------------------------------------------------------------------
  // Custom
  // ---------------------------------------------------------------------------

  /// Full-control dialog — bring your own body and actions.
  static Future<void> custom({
    required BuildContext context,
    required Widget body,
    String title = '',
    String? description,
    Widget? header,
    List<CrispDialogAction>? actions,
    bool dismissOnTouchOutside = true,
    bool dismissOnBackKey = true,
    CrispDialogTheme? theme,
  }) {
    return _show(
      context: context,
      title: title,
      description: description,
      body: body,
      header: header,
      actions: actions ?? [],
      dismissOnTouchOutside: dismissOnTouchOutside,
      dismissOnBackKey: dismissOnBackKey,
      theme: theme,
    );
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  static Widget _defaultIcon(IconData icon, Color color) {
    return Icon(icon, size: 48, color: color);
  }

  static Future<void> _show({
    required BuildContext context,
    required String title,
    String? description,
    Widget? body,
    Widget? header,
    required List<CrispDialogAction> actions,
    required bool dismissOnTouchOutside,
    required bool dismissOnBackKey,
    CrispDialogTheme? theme,
    Duration? autoDismiss,
  }) {
    final resolvedTheme = CrispDialogTheme.of(context).merge(theme);

    return showGeneralDialog(
      context: context,
      barrierDismissible: dismissOnTouchOutside,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black54,
      transitionDuration: resolvedTheme.animationDuration,
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return CrispTransition(
          animation: animation,
          type: resolvedTheme.animationType,
          child: child,
        );
      },
      pageBuilder: (context, animation, secondaryAnimation) {
        return PopScope(
          canPop: dismissOnBackKey,
          child: _AutoDismissWrapper(
            autoDismiss: autoDismiss,
            child: CrispDialogWidget(
              title: title,
              description: description,
              body: body,
              header: header,
              actions: actions,
              dismissOnTouchOutside: dismissOnTouchOutside,
            ),
          ),
        );
      },
    );
  }
}

/// Wraps a dialog and auto-dismisses it after [autoDismiss] if set.
class _AutoDismissWrapper extends StatefulWidget {
  final Duration? autoDismiss;
  final Widget child;

  const _AutoDismissWrapper({
    required this.autoDismiss,
    required this.child,
  });

  @override
  State<_AutoDismissWrapper> createState() => _AutoDismissWrapperState();
}

class _AutoDismissWrapperState extends State<_AutoDismissWrapper> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.autoDismiss != null) {
      _timer = Timer(widget.autoDismiss!, () {
        if (mounted) Navigator.of(context).pop();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
