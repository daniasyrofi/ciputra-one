import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

/// A page route tuned for shared-element detail screens, modeled on the
/// push grammar of reference-grade apps: the outgoing page dissolves *in
/// place*, progressively blurring and fading toward the background color
/// while the [Hero] flight carries the eye; the incoming page fades in
/// slightly behind that. No slide, no scale: the shared element is the
/// only actor, everything else steps back.
///
/// The pop is deliberately quicker than the push (leaving should never
/// cost more attention than arriving), and simply plays the same dissolve
/// in reverse, so the list sharpens back into focus.
class MorphPageRoute<T> extends PageRouteBuilder<T> {
  MorphPageRoute({
    required WidgetBuilder builder,
    this.curve = Curves.easeOutCubic,
  }) : super(
         transitionDuration: const Duration(milliseconds: 500),
         reverseTransitionDuration: const Duration(milliseconds: 340),
         pageBuilder: (context, animation, secondaryAnimation) =>
             builder(context),
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           // At rest the route is opaque and the page beneath no longer
           // paints; skip the filter stack entirely.
           if (animation.isCompleted) return child;

           final dissolve = CurvedAnimation(parent: animation, curve: curve);
           return Stack(
             fit: StackFit.expand,
             children: [
               // Dissolve the page underneath: progressive blur plus a
               // veil of the background color. Reads as the old page
               // receding out of focus, not being covered by a new one.
               IgnorePointer(
                 child: AnimatedBuilder(
                   animation: dissolve,
                   builder: (context, _) {
                     final v = dissolve.value;
                     return BackdropFilter(
                       filter: ImageFilter.blur(sigmaX: 12 * v, sigmaY: 12 * v),
                       child: ColoredBox(
                         color: Colors.white.withValues(alpha: 0.9 * v),
                       ),
                     );
                   },
                 ),
               ),
               FadeTransition(
                 opacity: CurvedAnimation(
                   parent: animation,
                   // Trails the dissolve a touch so the hero and the blur
                   // lead the transition, then the new page's chrome
                   // (back button, bottom bar) arrives.
                   curve: const Interval(0.25, 1, curve: Curves.easeOut),
                 ),
                 child: child,
               ),
             ],
           );
         },
       );

  final Curve curve;
}
