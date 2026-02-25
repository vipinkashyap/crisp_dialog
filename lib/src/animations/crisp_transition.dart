import 'package:flutter/material.dart';

import '../crisp_animation_type.dart';

/// Wraps a child widget with the appropriate entry animation.
class CrispTransition extends StatelessWidget {
  final Animation<double> animation;
  final CrispAnimationType type;
  final Widget child;

  const CrispTransition({
    super.key,
    required this.animation,
    required this.type,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    );

    switch (type) {
      case CrispAnimationType.scale:
        return ScaleTransition(
          scale: Tween<double>(begin: 0.85, end: 1.0).animate(curved),
          child: FadeTransition(opacity: curved, child: child),
        );

      case CrispAnimationType.slideUp:
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.15),
            end: Offset.zero,
          ).animate(curved),
          child: FadeTransition(opacity: curved, child: child),
        );

      case CrispAnimationType.slideRight:
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(-0.15, 0),
            end: Offset.zero,
          ).animate(curved),
          child: FadeTransition(opacity: curved, child: child),
        );

      case CrispAnimationType.fade:
        return FadeTransition(opacity: curved, child: child);
    }
  }
}
