import 'package:flutter/material.dart';

/// A page route tuned for shared-element detail screens: the underlying
/// page just fades in, since the [Hero] flight already carries the primary
/// motion. A busier page transition (slide, scale) underneath would fight
/// the morph instead of supporting it.
class MorphPageRoute<T> extends PageRouteBuilder<T> {
  MorphPageRoute({
    required WidgetBuilder builder,
    this.curve = Curves.easeOutCubic,
  }) : super(
          transitionDuration: const Duration(milliseconds: 550),
          reverseTransitionDuration: const Duration(milliseconds: 380),
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurvedAnimation(parent: animation, curve: curve),
              child: child,
            );
          },
        );

  final Curve curve;
}
