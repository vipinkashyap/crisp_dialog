import 'package:flutter/material.dart';

import 'crisp_animation_type.dart';
import 'crisp_button_theme.dart';

/// Global theming for all crisp_dialog instances.
///
/// Register as a [ThemeExtension] in your [MaterialApp]:
/// ```dart
/// MaterialApp(
///   theme: ThemeData(
///     extensions: [
///       CrispDialogTheme(
///         borderRadius: BorderRadius.circular(16),
///         animationType: CrispAnimationType.slideUp,
///       ),
///     ],
///   ),
/// );
/// ```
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
  final CrispAnimationType animationType;

  const CrispDialogTheme({
    this.backgroundColor,
    this.borderRadius,
    this.padding,
    this.titleStyle,
    this.descriptionStyle,
    this.primaryButtonTheme,
    this.secondaryButtonTheme,
    this.destructiveButtonTheme,
    this.shadow,
    this.maxWidth,
    this.animationDuration = const Duration(milliseconds: 250),
    this.animationType = CrispAnimationType.scale,
  });

  /// Resolve the theme from the widget tree, falling back to defaults.
  static CrispDialogTheme of(BuildContext context) {
    return Theme.of(context).extension<CrispDialogTheme>() ??
        const CrispDialogTheme();
  }

  /// Merge an instance-level override on top of this theme.
  CrispDialogTheme merge(CrispDialogTheme? other) {
    if (other == null) return this;
    return CrispDialogTheme(
      backgroundColor: other.backgroundColor ?? backgroundColor,
      borderRadius: other.borderRadius ?? borderRadius,
      padding: other.padding ?? padding,
      titleStyle: other.titleStyle ?? titleStyle,
      descriptionStyle: other.descriptionStyle ?? descriptionStyle,
      primaryButtonTheme: other.primaryButtonTheme ?? primaryButtonTheme,
      secondaryButtonTheme: other.secondaryButtonTheme ?? secondaryButtonTheme,
      destructiveButtonTheme:
          other.destructiveButtonTheme ?? destructiveButtonTheme,
      shadow: other.shadow ?? shadow,
      maxWidth: other.maxWidth ?? maxWidth,
      animationDuration: other.animationDuration,
      animationType: other.animationType,
    );
  }

  @override
  CrispDialogTheme copyWith({
    Color? backgroundColor,
    BorderRadius? borderRadius,
    EdgeInsets? padding,
    TextStyle? titleStyle,
    TextStyle? descriptionStyle,
    CrispButtonTheme? primaryButtonTheme,
    CrispButtonTheme? secondaryButtonTheme,
    CrispButtonTheme? destructiveButtonTheme,
    BoxShadow? shadow,
    double? maxWidth,
    Duration? animationDuration,
    CrispAnimationType? animationType,
  }) {
    return CrispDialogTheme(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      borderRadius: borderRadius ?? this.borderRadius,
      padding: padding ?? this.padding,
      titleStyle: titleStyle ?? this.titleStyle,
      descriptionStyle: descriptionStyle ?? this.descriptionStyle,
      primaryButtonTheme: primaryButtonTheme ?? this.primaryButtonTheme,
      secondaryButtonTheme: secondaryButtonTheme ?? this.secondaryButtonTheme,
      destructiveButtonTheme:
          destructiveButtonTheme ?? this.destructiveButtonTheme,
      shadow: shadow ?? this.shadow,
      maxWidth: maxWidth ?? this.maxWidth,
      animationDuration: animationDuration ?? this.animationDuration,
      animationType: animationType ?? this.animationType,
    );
  }

  @override
  CrispDialogTheme lerp(covariant CrispDialogTheme? other, double t) {
    if (other == null) return this;
    return CrispDialogTheme(
      backgroundColor: Color.lerp(backgroundColor, other.backgroundColor, t),
      borderRadius: BorderRadius.lerp(borderRadius, other.borderRadius, t),
      padding: EdgeInsets.lerp(padding, other.padding, t),
      titleStyle: TextStyle.lerp(titleStyle, other.titleStyle, t),
      descriptionStyle:
          TextStyle.lerp(descriptionStyle, other.descriptionStyle, t),
      primaryButtonTheme: CrispButtonTheme.lerp(
        primaryButtonTheme,
        other.primaryButtonTheme,
        t,
      ),
      secondaryButtonTheme: CrispButtonTheme.lerp(
        secondaryButtonTheme,
        other.secondaryButtonTheme,
        t,
      ),
      destructiveButtonTheme: CrispButtonTheme.lerp(
        destructiveButtonTheme,
        other.destructiveButtonTheme,
        t,
      ),
      maxWidth: t < 0.5 ? maxWidth : other.maxWidth,
      animationDuration: t < 0.5 ? animationDuration : other.animationDuration,
      animationType: t < 0.5 ? animationType : other.animationType,
    );
  }

  // ---------------------------------------------------------------------------
  // Presets
  // ---------------------------------------------------------------------------

  /// A light theme preset with sensible defaults.
  static CrispDialogTheme light() {
    return CrispDialogTheme(
      backgroundColor: Colors.white,
      borderRadius: BorderRadius.circular(16),
      padding: const EdgeInsets.all(24),
      titleStyle: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: Color(0xFF1A1A1A),
      ),
      descriptionStyle: const TextStyle(
        fontSize: 14,
        color: Color(0xFF6B7280),
      ),
      primaryButtonTheme: CrispButtonTheme(
        backgroundColor: const Color(0xFF0057FF),
        foregroundColor: Colors.white,
        borderRadius: BorderRadius.circular(10),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      ),
      secondaryButtonTheme: CrispButtonTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFF0057FF),
        borderRadius: BorderRadius.circular(10),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      ),
      destructiveButtonTheme: CrispButtonTheme(
        backgroundColor: const Color(0xFFDC2626),
        foregroundColor: Colors.white,
        borderRadius: BorderRadius.circular(10),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      ),
      shadow: const BoxShadow(
        color: Color(0x1A000000),
        blurRadius: 24,
        offset: Offset(0, 8),
      ),
      maxWidth: 340,
      animationType: CrispAnimationType.scale,
      animationDuration: const Duration(milliseconds: 250),
    );
  }

  /// A dark theme preset with sensible defaults.
  static CrispDialogTheme dark() {
    return CrispDialogTheme(
      backgroundColor: const Color(0xFF1E1E2E),
      borderRadius: BorderRadius.circular(16),
      padding: const EdgeInsets.all(24),
      titleStyle: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: Color(0xFFF1F1F3),
      ),
      descriptionStyle: const TextStyle(
        fontSize: 14,
        color: Color(0xFF9CA3AF),
      ),
      primaryButtonTheme: CrispButtonTheme(
        backgroundColor: const Color(0xFF3B82F6),
        foregroundColor: Colors.white,
        borderRadius: BorderRadius.circular(10),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      ),
      secondaryButtonTheme: CrispButtonTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFF93C5FD),
        borderRadius: BorderRadius.circular(10),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      ),
      destructiveButtonTheme: CrispButtonTheme(
        backgroundColor: const Color(0xFFEF4444),
        foregroundColor: Colors.white,
        borderRadius: BorderRadius.circular(10),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      ),
      shadow: const BoxShadow(
        color: Color(0x40000000),
        blurRadius: 24,
        offset: Offset(0, 8),
      ),
      maxWidth: 340,
      animationType: CrispAnimationType.scale,
      animationDuration: const Duration(milliseconds: 250),
    );
  }
}
