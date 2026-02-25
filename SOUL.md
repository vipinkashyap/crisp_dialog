# SOUL.md — crisp_dialog

> This document defines the vision, architecture, API design, and implementation plan for `crisp_dialog`. It is the source of truth for anyone building or contributing to this package.

---

## What is crisp_dialog?

`crisp_dialog` is a Flutter package for production-grade, design-system-friendly, async-aware dialogs. It fills a gap that existing packages (`awesome_dialog`, `rflutter_alert`, `quickalert`) leave open: none of them handle async button flows cleanly, integrate with Flutter's theme system, or offer a composable, type-safe API.

**The one-line pitch:** dialogs that handle your async logic, match your design system, and don't make you fight the API.

---

## Core Problems Being Solved

1. **God-object constructors** — existing packages dump 30+ nullable params into one constructor with silent "this is ignored if X is set" rules. We use a builder/typed approach instead.
2. **No async button states** — you can't return a `Future` from a button and have the dialog handle loading/error inline. Every team ends up writing their own wrapper.
3. **No theming** — customization is per-instance only. No way to set a global dialog style via `MaterialApp`.
4. **Baked-in assets** — Lottie files bundled inside the package make it impossible to swap animations or add custom types without forking.
5. **No programmatic control** — once a dialog is open, you can't update its state (e.g., swap a button to a spinner, show an inline error message).

---

## Package Identity

- **Package name:** `crisp_dialog`
- **Pub.dev description:** Production-grade Flutter dialogs with async-aware buttons, design-system theming, and a composable API.
- **Minimum Flutter SDK:** 3.10.0 (enables `ThemeExtension`, sealed classes, modern patterns)
- **Zero mandatory dependencies** — no Lottie, no Rive, no animation libraries required. These are optional via widget slots.
- **Dart 3.x** — use sealed classes, patterns, and records where appropriate.

---

## API Design

### Philosophy

- Every dialog type is a **named constructor or factory** on `CrispDialog`, not a flag enum passed to a single constructor.
- Buttons can return `Future<void>` — the dialog manages the loading state automatically.
- The header is a **widget slot**, not a bundled asset.
- Global styling lives in `CrispDialogTheme`, a `ThemeExtension`.

---

### CrispDialog — Core Class

```dart
class CrispDialog {
  // Confirm: two buttons, async-safe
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
  });

  // Info: single OK button
  static Future<void> info({...});

  // Warning: confirm/cancel with warning styling
  static Future<void> warning({...});

  // Error: single dismiss button with error styling
  static Future<void> error({...});

  // Success: auto-dismisses or single button
  static Future<void> success({
    Duration? autoDismiss,
    ...
  });

  // Custom: full control, no preset styling
  static Future<void> custom({
    required BuildContext context,
    required Widget body,
    List<CrispDialogAction>? actions,
    ...
  });
}
```

### CrispDialogAction

```dart
class CrispDialogAction {
  final String label;
  final FutureOr<void> Function()? onPressed;
  final CrispActionStyle style; // primary | secondary | destructive
  final bool autoDismiss; // default: true

  const CrispDialogAction({
    required this.label,
    this.onPressed,
    this.style = CrispActionStyle.primary,
    this.autoDismiss = true,
  });
}
```

### Async Button Behavior

When `onConfirm` or any action callback returns a `Future`:
1. Button shows a `CircularProgressIndicator` in place of its label.
2. All other buttons are disabled.
3. If the future completes successfully → dialog dismisses (if `autoDismiss: true`).
4. If the future throws → dialog shows an inline error message below the buttons. It does **not** crash or auto-dismiss.
5. The error message is clearable and the user can retry.

---

### CrispDialogTheme (ThemeExtension)

```dart
class CrispDialogTheme extends ThemeExtension<CrispDialogTheme> {
  final Color? backgroundColor;
  final BorderRadius? borderRadius;
  final EdgeInsets? padding;
  final TextStyle? titleStyle;
  final TextStyle? descriptionStyle;
  final CrispButtonTheme? primaryButtonTheme;
  final CrispButtonTheme? secondaryButtonTheme;
  final CrispButtonTheme? destructiveButtonTheme;
  final BoxShadow? shadow;
  final double? maxWidth;
  final Duration animationDuration;
  final CrispAnimationType animationType; // scale | slideUp | slideRight | fade

  const CrispDialogTheme({...});

  // Usage in MaterialApp:
  // theme: ThemeData(extensions: [CrispDialogTheme(...)])
}
```

### CrispButtonTheme

```dart
class CrispButtonTheme {
  final Color? backgroundColor;
  final Color? foregroundColor;
  final BorderRadius? borderRadius;
  final TextStyle? textStyle;
  final EdgeInsets? padding;
}
```

---

## File Structure

```
crisp_dialog/
├── lib/
│   ├── crisp_dialog.dart              # Barrel export
│   └── src/
│       ├── crisp_dialog.dart          # Main CrispDialog static API
│       ├── crisp_dialog_widget.dart   # The actual dialog widget (StatefulWidget)
│       ├── crisp_dialog_theme.dart    # CrispDialogTheme ThemeExtension
│       ├── crisp_dialog_action.dart   # CrispDialogAction model
│       ├── crisp_button_theme.dart    # CrispButtonTheme model
│       ├── crisp_action_style.dart    # Enum: primary | secondary | destructive
│       ├── crisp_animation_type.dart  # Enum: scale | slideUp | slideRight | fade
│       ├── widgets/
│       │   ├── crisp_button.dart      # Async-aware button widget
│       │   ├── crisp_dialog_header.dart
│       │   └── crisp_dialog_body.dart
│       └── animations/
│           └── crisp_transition.dart  # Entry animation wrapper
├── example/
│   └── lib/
│       └── main.dart                  # Shows all dialog types
├── test/
│   ├── crisp_dialog_test.dart
│   └── crisp_button_test.dart
├── CHANGELOG.md
├── README.md
├── SOUL.md                            # This file
└── pubspec.yaml
```

---

## pubspec.yaml

```yaml
name: crisp_dialog
description: Production-grade Flutter dialogs with async-aware buttons, design-system theming, and a composable API.
version: 0.1.0
homepage: https://github.com/[your-org]/crisp_dialog

environment:
  sdk: '>=3.0.0 <4.0.0'
  flutter: '>=3.10.0'

dependencies:
  flutter:
    sdk: flutter

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0
```

No runtime dependencies beyond Flutter itself.

---

## Implementation Milestones

### Milestone 1 — Core Foundation
- [ ] `CrispDialogTheme` with `ThemeExtension` and `lerp`
- [ ] `CrispDialogWidget` — base StatefulWidget with entry animation
- [ ] `CrispButton` — async-aware button (idle → loading → error states)
- [ ] `CrispDialog.confirm()` working end-to-end with async support
- [ ] `CrispDialog.info()` and `CrispDialog.error()`

### Milestone 2 — Full Dialog Suite
- [ ] `CrispDialog.warning()`, `.success()`, `.custom()`
- [ ] `autoDismiss` duration support for success dialogs
- [ ] Inline error display on async failure
- [ ] `CrispAnimationType` variants all working

### Milestone 3 — Polish & DX
- [ ] `CrispDialogTheme` default presets (light, dark)
- [ ] `dismissOnTouchOutside` barrier animation
- [ ] Keyboard-aware padding (respects `viewInsets`)
- [ ] `Semantics` labels for accessibility
- [ ] Full example app showing all variants

### Milestone 4 — Release
- [ ] Tests covering: async success, async failure, dismiss behavior, theme inheritance
- [ ] README with usage examples and GIF demo
- [ ] CHANGELOG
- [ ] Pub.dev publish (`pub publish --dry-run` passing)

---

## Design Decisions & Rationale

| Decision | Why |
|---|---|
| Static factory methods on `CrispDialog` | Ergonomic call site — `CrispDialog.confirm(...)` reads clearly and is easy to find via IDE autocomplete |
| `FutureOr<void>` callbacks | Supports both sync and async handlers without two separate parameters |
| `ThemeExtension` for theming | First-class Flutter approach; survives `Theme.of(context)` lookups naturally |
| No bundled Lottie/Rive | Keeps package lightweight; header is a widget slot so teams bring their own assets |
| Inline error display on async failure | Better UX than dismissing and re-showing — user context is preserved |
| `autoDismiss: true` on actions by default | Matches user expectation; override to `false` for custom flows |
| Zero dependencies | Easier maintenance, no version conflicts, smaller pub.dev footprint |

---

## What NOT to Build (Scope Boundaries)

- **No bottom sheet variant** — that's a separate package concern
- **No toast/snackbar** — out of scope
- **No bundled icon sets or Lottie files** — widget slots only
- **No complex multi-step wizard** — `custom()` covers advanced use cases; wizard flows are app-level concerns
- **No web-specific layouts** — `maxWidth` in theme is sufficient

---

## Example Usage (Target API Feel)

```dart
// Simple confirm
await CrispDialog.confirm(
  context: context,
  title: 'Delete Record',
  description: 'This cannot be undone.',
  onConfirm: () async {
    await api.deleteRecord(id);
  },
);

// With custom header widget
await CrispDialog.success(
  context: context,
  title: 'Appointment Booked',
  header: LottieBuilder.asset('assets/success.json'),
  autoDismiss: const Duration(seconds: 2),
);

// Global theme in MaterialApp
MaterialApp(
  theme: ThemeData(
    extensions: [
      CrispDialogTheme(
        borderRadius: BorderRadius.circular(16),
        animationType: CrispAnimationType.slideUp,
        primaryButtonTheme: CrispButtonTheme(
          backgroundColor: Color(0xFF0057FF),
        ),
      ),
    ],
  ),
);
```

---

## Notes for Cowork / AI Agents

- Start with Milestone 1 only. Do not jump to Milestone 2 until `CrispButton` async states are working correctly.
- The `CrispButton` widget is the most critical piece — get loading and error states right before styling anything.
- Always resolve theme by merging: instance-level theme > `CrispDialogTheme.of(context)` > hardcoded defaults.
- Use `showGeneralDialog` (not `showDialog`) so we have full control over the barrier and transition.
- Do not add any dependencies to `pubspec.yaml` without updating this document first.