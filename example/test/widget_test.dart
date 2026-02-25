import 'package:crisp_dialog/crisp_dialog.dart';
import 'package:crisp_dialog_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Example app renders all demo buttons', (tester) async {
    await tester.pumpWidget(const CrispDialogExampleApp());

    expect(find.text('crisp_dialog'), findsOneWidget);
    expect(find.text('Confirm Dialog'), findsOneWidget);
    expect(find.text('Confirm (async error)'), findsOneWidget);
    expect(find.text('Info Dialog'), findsOneWidget);
    expect(find.text('Warning Dialog'), findsOneWidget);
    expect(find.text('Error Dialog'), findsOneWidget);
    expect(find.text('Success (auto-dismiss)'), findsOneWidget);
    expect(find.text('Custom Dialog'), findsOneWidget);
  });

  testWidgets('Confirm dialog opens and shows content', (tester) async {
    await tester.pumpWidget(const CrispDialogExampleApp());

    await tester.tap(find.text('Confirm Dialog'));
    await tester.pumpAndSettle();

    expect(find.text('Delete Record'), findsOneWidget);
    expect(find.text('This action cannot be undone. Are you sure?'),
        findsOneWidget);
    expect(find.text('Confirm'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
  });

  testWidgets('Confirm dialog cancel dismisses', (tester) async {
    await tester.pumpWidget(const CrispDialogExampleApp());

    await tester.tap(find.text('Confirm Dialog'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Delete Record'), findsNothing);
  });

  testWidgets('Confirm dialog shows loading on async confirm', (tester) async {
    await tester.pumpWidget(const CrispDialogExampleApp());

    await tester.tap(find.text('Confirm Dialog'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Confirm'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Wait for the 2-second delay to complete
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Delete Record'), findsNothing); // dismissed
  });

  testWidgets('Async error dialog shows inline error', (tester) async {
    await tester.pumpWidget(const CrispDialogExampleApp());

    await tester.tap(find.text('Confirm (async error)'));
    await tester.pumpAndSettle();

    expect(find.text('Submit Payment'), findsOneWidget);

    await tester.tap(find.text('Pay Now'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    // Error should be displayed inline
    expect(find.text('Submit Payment'), findsOneWidget);
    expect(find.textContaining('Network timeout'), findsOneWidget);
  });

  testWidgets('Info dialog opens and dismisses', (tester) async {
    await tester.pumpWidget(const CrispDialogExampleApp());

    await tester.tap(find.text('Info Dialog'));
    await tester.pumpAndSettle();

    expect(find.text('App Updated'), findsOneWidget);
    expect(find.byIcon(Icons.info_outline), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text('App Updated'), findsNothing);
  });

  testWidgets('Warning dialog opens with correct buttons', (tester) async {
    await tester.pumpWidget(const CrispDialogExampleApp());

    await tester.tap(find.text('Warning Dialog'));
    await tester.pumpAndSettle();

    expect(find.text('Unsaved Changes'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    expect(find.text('Discard'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
  });

  testWidgets('Error dialog opens with dismiss button', (tester) async {
    await tester.pumpWidget(const CrispDialogExampleApp());

    await tester.tap(find.text('Error Dialog'));
    await tester.pumpAndSettle();

    expect(find.text('Upload Failed'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    expect(find.text('Dismiss'), findsOneWidget);
  });

  testWidgets('Success dialog auto-dismisses', (tester) async {
    await tester.pumpWidget(const CrispDialogExampleApp());

    await tester.tap(find.text('Success (auto-dismiss)'));
    await tester.pumpAndSettle();

    expect(find.text('Appointment Booked'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Appointment Booked'), findsNothing);
  });

  testWidgets('Custom dialog renders body and actions', (tester) async {
    await tester.pumpWidget(const CrispDialogExampleApp());

    await tester.tap(find.text('Custom Dialog'));
    await tester.pumpAndSettle();

    expect(find.text('Rate This App'), findsOneWidget);
    expect(find.byIcon(Icons.star), findsNWidgets(4));
    expect(find.byIcon(Icons.star_border), findsOneWidget);
    expect(find.text('Submit'), findsOneWidget);
    expect(find.text('Not Now'), findsOneWidget);
  });

  testWidgets('App uses CrispDialogTheme from ThemeExtension', (tester) async {
    await tester.pumpWidget(const CrispDialogExampleApp());

    // Verify the theme extension is applied
    final context = tester.element(find.byType(Scaffold));
    final theme = CrispDialogTheme.of(context);
    expect(theme.animationType, CrispAnimationType.scale);
    expect(
      theme.borderRadius,
      const BorderRadius.all(Radius.circular(20)),
    );
  });
}
