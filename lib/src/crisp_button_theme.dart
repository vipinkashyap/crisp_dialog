import 'package:flutter/material.dart';

/// Styling configuration for a single button style (primary, secondary, destructive).
class CrispButtonTheme {
  final Color? backgroundColor;
  final Color? foregroundColor;
  final BorderRadius? borderRadius;
  final TextStyle? textStyle;
  final EdgeInsets? padding;

  const CrispButtonTheme({
    this.backgroundColor,
    this.foregroundColor,
    this.borderRadius,
    this.textStyle,
    this.padding,
  });

  /// Linearly interpolate between two [CrispButtonTheme]s.
  static CrispButtonTheme? lerp(
    CrispButtonTheme? a,
    CrispButtonTheme? b,
    double t,
  ) {
    if (a == null && b == null) return null;
    return CrispButtonTheme(
      backgroundColor: Color.lerp(a?.backgroundColor, b?.backgroundColor, t),
      foregroundColor: Color.lerp(a?.foregroundColor, b?.foregroundColor, t),
      borderRadius: BorderRadius.lerp(a?.borderRadius, b?.borderRadius, t),
      textStyle: TextStyle.lerp(a?.textStyle, b?.textStyle, t),
      padding: EdgeInsets.lerp(a?.padding, b?.padding, t),
    );
  }

  CrispButtonTheme copyWith({
    Color? backgroundColor,
    Color? foregroundColor,
    BorderRadius? borderRadius,
    TextStyle? textStyle,
    EdgeInsets? padding,
  }) {
    return CrispButtonTheme(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      foregroundColor: foregroundColor ?? this.foregroundColor,
      borderRadius: borderRadius ?? this.borderRadius,
      textStyle: textStyle ?? this.textStyle,
      padding: padding ?? this.padding,
    );
  }
}
