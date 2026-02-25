import 'dart:async';

import 'crisp_action_style.dart';

/// A single action button displayed in a crisp dialog.
///
/// The [onPressed] callback can return a [Future], in which case the button
/// will automatically show a loading indicator and disable sibling buttons
/// until the future completes.
class CrispDialogAction {
  /// The label displayed on the button.
  final String label;

  /// Callback invoked when the button is tapped.
  ///
  /// If this returns a [Future], the dialog will show a loading state
  /// on this button and disable all other buttons until the future completes.
  /// If the future throws, an inline error message is displayed.
  final FutureOr<void> Function()? onPressed;

  /// Visual style of the button.
  final CrispActionStyle style;

  /// Whether the dialog should automatically dismiss after [onPressed]
  /// completes successfully. Defaults to `true`.
  final bool autoDismiss;

  const CrispDialogAction({
    required this.label,
    this.onPressed,
    this.style = CrispActionStyle.primary,
    this.autoDismiss = true,
  });
}
