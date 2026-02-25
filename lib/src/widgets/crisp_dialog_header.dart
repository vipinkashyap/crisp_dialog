import 'package:flutter/material.dart';

/// Renders the dialog header area.
///
/// If [header] is provided, it is displayed as-is (custom widget slot).
/// Otherwise a default icon based on the dialog type can be shown.
class CrispDialogHeader extends StatelessWidget {
  final Widget? header;

  const CrispDialogHeader({super.key, this.header});

  @override
  Widget build(BuildContext context) {
    if (header == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 120),
        child: header!,
      ),
    );
  }
}
