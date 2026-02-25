import 'package:flutter/material.dart';

import 'crisp_dialog_action.dart';
import 'crisp_dialog_theme.dart';
import 'widgets/crisp_button.dart';
import 'widgets/crisp_dialog_body.dart';
import 'widgets/crisp_dialog_header.dart';

/// The actual dialog widget displayed inside [showGeneralDialog].
///
/// Manages async button states, inline error display, and layout.
class CrispDialogWidget extends StatefulWidget {
  final String title;
  final String? description;
  final Widget? body;
  final Widget? header;
  final List<CrispDialogAction> actions;
  final bool dismissOnTouchOutside;

  const CrispDialogWidget({
    super.key,
    required this.title,
    this.description,
    this.body,
    this.header,
    this.actions = const [],
    this.dismissOnTouchOutside = true,
  });

  @override
  State<CrispDialogWidget> createState() => _CrispDialogWidgetState();
}

class _CrispDialogWidgetState extends State<CrispDialogWidget> {
  /// Index of the currently-loading button, or -1 if none.
  int _loadingIndex = -1;

  /// Inline error message, shown below the buttons.
  String? _errorMessage;

  bool get _isAnyLoading => _loadingIndex != -1;

  Future<void> _handleAction(int index) async {
    final action = widget.actions[index];
    final callback = action.onPressed;

    // No callback — just dismiss if autoDismiss.
    if (callback == null) {
      if (action.autoDismiss && mounted) Navigator.of(context).pop();
      return;
    }

    final result = callback();

    if (result is Future<void>) {
      // Async path — show loading, await, handle success/error.
      setState(() {
        _loadingIndex = index;
        _errorMessage = null;
      });

      try {
        await result;
        if (mounted) {
          setState(() => _loadingIndex = -1);
          if (action.autoDismiss && mounted) Navigator.of(context).pop();
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _loadingIndex = -1;
            _errorMessage = e.toString();
          });
        }
      }
    } else {
      // Synchronous callback — just dismiss.
      if (action.autoDismiss && mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = CrispDialogTheme.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      label: 'Dialog: ${widget.title}',
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(
            MediaQuery.of(context).viewInsets.bottom > 0 ? 16 : 32,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: theme.maxWidth ?? 340),
            child: Material(
              color: theme.backgroundColor ?? colorScheme.surface,
              borderRadius:
                  theme.borderRadius ?? BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              elevation: theme.shadow != null ? 0 : 8,
              child: Container(
                decoration: theme.shadow != null
                    ? BoxDecoration(
                        borderRadius: theme.borderRadius ??
                            BorderRadius.circular(16),
                        boxShadow: [theme.shadow!],
                      )
                    : null,
                padding: theme.padding ??
                    const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CrispDialogHeader(header: widget.header),
                    CrispDialogBody(
                      title: widget.title,
                      description: widget.description,
                      body: widget.body,
                    ),
                    if (widget.actions.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      _buildActions(),
                    ],
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 12),
                      _buildError(colorScheme),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActions() {
    if (widget.actions.length == 2) {
      return Row(
        children: [
          Expanded(child: _buildButton(1)), // secondary (left)
          const SizedBox(width: 12),
          Expanded(child: _buildButton(0)), // primary (right)
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < widget.actions.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          _buildButton(i),
        ],
      ],
    );
  }

  Widget _buildButton(int index) {
    final action = widget.actions[index];
    return CrispButton(
      label: action.label,
      style: action.style,
      isLoading: _loadingIndex == index,
      enabled: !_isAnyLoading,
      onPressed: () => _handleAction(index),
    );
  }

  Widget _buildError(ColorScheme colorScheme) {
    return Semantics(
      label: 'Error: $_errorMessage. Tap to dismiss.',
      button: true,
      child: GestureDetector(
        onTap: () => setState(() => _errorMessage = null),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: colorScheme.error.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(Icons.error_outline, size: 16, color: colorScheme.error),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _errorMessage!,
                  style: TextStyle(fontSize: 13, color: colorScheme.error),
                ),
              ),
              Icon(Icons.close, size: 14, color: colorScheme.error),
            ],
          ),
        ),
      ),
    );
  }
}
