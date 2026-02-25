import 'package:flutter/material.dart';

import '../crisp_dialog_theme.dart';

/// Renders the title + description (or custom body) of a dialog.
class CrispDialogBody extends StatelessWidget {
  final String title;
  final String? description;
  final Widget? body;

  const CrispDialogBody({
    super.key,
    required this.title,
    this.description,
    this.body,
  });

  @override
  Widget build(BuildContext context) {
    final theme = CrispDialogTheme.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: theme.titleStyle ??
              textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
        if (description != null) ...[
          const SizedBox(height: 8),
          Text(
            description!,
            style: theme.descriptionStyle ??
                textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.7),
                ),
            textAlign: TextAlign.center,
          ),
        ],
        if (body != null) ...[
          const SizedBox(height: 16),
          body!,
        ],
      ],
    );
  }
}
