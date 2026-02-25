import 'package:crisp_dialog/crisp_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Helper to wrap a widget in MaterialApp for testing.
Widget _app({CrispDialogTheme? theme, required Widget child}) {
  return MaterialApp(
    theme: ThemeData(
      extensions: [if (theme != null) theme],
    ),
    home: child,
  );
}

/// A scaffold with a button that shows a dialog via the provided callback.
Widget _dialogLauncher(Future<void> Function(BuildContext) showDialog) {
  return _app(
    child: Builder(
      builder: (context) => Scaffold(
        body: ElevatedButton(
          onPressed: () => showDialog(context),
          child: const Text('Launch'),
        ),
      ),
    ),
  );
}

void main() {
  group('CrispDialog.confirm', () {
    testWidgets('shows title and description', (tester) async {
      await tester.pumpWidget(_dialogLauncher((ctx) {
        return CrispDialog.confirm(
          context: ctx,
          title: 'Delete Item',
          description: 'Are you sure?',
        );
      }));

      await tester.tap(find.text('Launch'));
      await tester.pumpAndSettle();

      expect(find.text('Delete Item'), findsOneWidget);
      expect(find.text('Are you sure?'), findsOneWidget);
      expect(find.text('Confirm'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets('cancel button dismisses dialog', (tester) async {
      var cancelled = false;
      await tester.pumpWidget(_dialogLauncher((ctx) {
        return CrispDialog.confirm(
          context: ctx,
          title: 'Test',
          onCancel: () => cancelled = true,
        );
      }));

      await tester.tap(find.text('Launch'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(cancelled, isTrue);
      expect(find.text('Test'), findsNothing); // dialog dismissed
    });

    testWidgets('async confirm shows loading then dismisses on success',
        (tester) async {
      var confirmed = false;
      await tester.pumpWidget(_dialogLauncher((ctx) {
        return CrispDialog.confirm(
          context: ctx,
          title: 'Async Test',
          onConfirm: () async {
            await Future.delayed(const Duration(milliseconds: 500));
            confirmed = true;
          },
        );
      }));

      await tester.tap(find.text('Launch'));
      await tester.pumpAndSettle();

      // Tap confirm
      await tester.tap(find.text('Confirm'));
      await tester.pump(); // start the future

      // Should show a loading indicator
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Wait for the future to complete
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      expect(confirmed, isTrue);
      expect(find.text('Async Test'), findsNothing); // dialog dismissed
    });

    testWidgets('async confirm shows inline error on failure', (tester) async {
      await tester.pumpWidget(_dialogLauncher((ctx) {
        return CrispDialog.confirm(
          context: ctx,
          title: 'Error Test',
          onConfirm: () async {
            await Future.delayed(const Duration(milliseconds: 100));
            throw Exception('Network error');
          },
        );
      }));

      await tester.tap(find.text('Launch'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Confirm'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      // Dialog should still be visible with error message
      expect(find.text('Error Test'), findsOneWidget);
      expect(find.textContaining('Network error'), findsOneWidget);

      // Error should be clearable
      await tester.tap(find.textContaining('Network error'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Network error'), findsNothing);
    });

    testWidgets('custom button text works', (tester) async {
      await tester.pumpWidget(_dialogLauncher((ctx) {
        return CrispDialog.confirm(
          context: ctx,
          title: 'Custom Text',
          confirmText: 'Yes, Delete',
          cancelText: 'Nope',
        );
      }));

      await tester.tap(find.text('Launch'));
      await tester.pumpAndSettle();

      expect(find.text('Yes, Delete'), findsOneWidget);
      expect(find.text('Nope'), findsOneWidget);
    });
  });

  group('CrispDialog.info', () {
    testWidgets('shows info dialog with OK button', (tester) async {
      await tester.pumpWidget(_dialogLauncher((ctx) {
        return CrispDialog.info(
          context: ctx,
          title: 'Info Title',
          description: 'Some info here.',
        );
      }));

      await tester.tap(find.text('Launch'));
      await tester.pumpAndSettle();

      expect(find.text('Info Title'), findsOneWidget);
      expect(find.text('Some info here.'), findsOneWidget);
      expect(find.text('OK'), findsOneWidget);
      expect(find.byIcon(Icons.info_outline), findsOneWidget);
    });

    testWidgets('OK dismisses dialog', (tester) async {
      await tester.pumpWidget(_dialogLauncher((ctx) {
        return CrispDialog.info(
          context: ctx,
          title: 'Dismissable',
        );
      }));

      await tester.tap(find.text('Launch'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(find.text('Dismissable'), findsNothing);
    });
  });

  group('CrispDialog.error', () {
    testWidgets('shows error dialog with icon', (tester) async {
      await tester.pumpWidget(_dialogLauncher((ctx) {
        return CrispDialog.error(
          context: ctx,
          title: 'Upload Failed',
          description: 'File too big.',
        );
      }));

      await tester.tap(find.text('Launch'));
      await tester.pumpAndSettle();

      expect(find.text('Upload Failed'), findsOneWidget);
      expect(find.text('File too big.'), findsOneWidget);
      expect(find.text('Dismiss'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });
  });

  group('CrispDialog.warning', () {
    testWidgets('shows warning dialog with icon', (tester) async {
      await tester.pumpWidget(_dialogLauncher((ctx) {
        return CrispDialog.warning(
          context: ctx,
          title: 'Unsaved Changes',
          description: 'You will lose your work.',
        );
      }));

      await tester.tap(find.text('Launch'));
      await tester.pumpAndSettle();

      expect(find.text('Unsaved Changes'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    });
  });

  group('CrispDialog.success', () {
    testWidgets('auto-dismiss closes after duration', (tester) async {
      await tester.pumpWidget(_dialogLauncher((ctx) {
        return CrispDialog.success(
          context: ctx,
          title: 'Done!',
          autoDismiss: const Duration(seconds: 1),
        );
      }));

      await tester.tap(find.text('Launch'));
      await tester.pumpAndSettle();

      expect(find.text('Done!'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);

      // Should auto-dismiss after 1 second
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(find.text('Done!'), findsNothing);
    });

    testWidgets('shows OK button when no autoDismiss', (tester) async {
      await tester.pumpWidget(_dialogLauncher((ctx) {
        return CrispDialog.success(
          context: ctx,
          title: 'Saved',
        );
      }));

      await tester.tap(find.text('Launch'));
      await tester.pumpAndSettle();

      expect(find.text('OK'), findsOneWidget);
    });
  });

  group('CrispDialog.custom', () {
    testWidgets('renders custom body and actions', (tester) async {
      await tester.pumpWidget(_dialogLauncher((ctx) {
        return CrispDialog.custom(
          context: ctx,
          title: 'Custom',
          body: const Text('Custom body content'),
          actions: const [
            CrispDialogAction(
              label: 'Submit',
              style: CrispActionStyle.primary,
            ),
            CrispDialogAction(
              label: 'Skip',
              style: CrispActionStyle.secondary,
            ),
          ],
        );
      }));

      await tester.tap(find.text('Launch'));
      await tester.pumpAndSettle();

      expect(find.text('Custom'), findsOneWidget);
      expect(find.text('Custom body content'), findsOneWidget);
      expect(find.text('Submit'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
    });
  });

  group('CrispDialogTheme', () {
    testWidgets('inherits theme from ThemeExtension', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            extensions: [
              CrispDialogTheme(
                titleStyle: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
            ],
          ),
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => CrispDialog.info(
                  context: context,
                  title: 'Themed',
                ),
                child: const Text('Launch'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Launch'));
      await tester.pumpAndSettle();

      // The title should be visible
      expect(find.text('Themed'), findsOneWidget);

      // Verify the dialog's Material widget uses the custom border radius.
      // Find the Material that has our custom borderRadius (the dialog card).
      final materials = tester.widgetList<Material>(find.byType(Material));
      final dialogMaterial = materials.firstWhere(
        (m) => m.borderRadius == BorderRadius.circular(24),
        orElse: () => throw StateError('No Material with borderRadius 24 found'),
      );
      expect(dialogMaterial.borderRadius, BorderRadius.circular(24));
    });

    test('light() preset has expected values', () {
      final theme = CrispDialogTheme.light();
      expect(theme.backgroundColor, Colors.white);
      expect(theme.maxWidth, 340);
      expect(theme.primaryButtonTheme, isNotNull);
      expect(theme.primaryButtonTheme!.backgroundColor,
          const Color(0xFF0057FF));
    });

    test('dark() preset has expected values', () {
      final theme = CrispDialogTheme.dark();
      expect(theme.backgroundColor, const Color(0xFF1E1E2E));
      expect(theme.maxWidth, 340);
      expect(theme.primaryButtonTheme, isNotNull);
      expect(theme.primaryButtonTheme!.backgroundColor,
          const Color(0xFF3B82F6));
    });

    test('merge overrides correctly', () {
      final base = CrispDialogTheme.light();
      const themeOverride = CrispDialogTheme(maxWidth: 500);
      final merged = base.merge(themeOverride);

      expect(merged.maxWidth, 500);
      expect(merged.backgroundColor, Colors.white); // kept from base
    });

    test('copyWith works', () {
      const theme = CrispDialogTheme(maxWidth: 300);
      final copy = theme.copyWith(maxWidth: 400);
      expect(copy.maxWidth, 400);
      expect(copy.animationType, CrispAnimationType.scale); // default kept
    });

    test('lerp interpolates correctly', () {
      final a = CrispDialogTheme.light();
      final b = CrispDialogTheme.dark();
      final mid = a.lerp(b, 0.5);

      // backgroundColor should be interpolated
      expect(mid.backgroundColor, isNotNull);
      expect(mid.backgroundColor, isNot(Colors.white));
      expect(mid.backgroundColor, isNot(const Color(0xFF1E1E2E)));
    });
  });

  group('Accessibility', () {
    testWidgets('dialog has semantics label', (tester) async {
      await tester.pumpWidget(_dialogLauncher((ctx) {
        return CrispDialog.info(
          context: ctx,
          title: 'Accessible Dialog',
        );
      }));

      await tester.tap(find.text('Launch'));
      await tester.pumpAndSettle();

      expect(
        find.bySemanticsLabel('Dialog: Accessible Dialog'),
        findsOneWidget,
      );
    });
  });
}
