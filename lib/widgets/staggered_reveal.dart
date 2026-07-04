import 'package:flutter/material.dart';

/// A design-system primitive that fades and slides up a list of children
/// in sequence, driven by a single [animation] (0 to 1). Purely
/// presentational: it does not decide *when* that animation starts, so it
/// composes with any trigger, a route completing, a delay, a button.
class StaggeredReveal extends StatelessWidget {
  const StaggeredReveal({
    super.key,
    required this.animation,
    required this.children,
    this.itemFraction = 0.6,
    this.slideDistance = 16,
    this.curve = Curves.easeOutCubic,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.spacing = 0,
  });

  /// Drives the whole sequence. 0 = nothing revealed, 1 = fully revealed.
  final Animation<double> animation;
  final List<Widget> children;

  /// How much of the *total* timeline each item's own fade/slide spans
  /// (0 to 1). Higher overlaps consecutive items more; lower reads as a
  /// crisper, more distinct staggered beat.
  final double itemFraction;
  final double slideDistance;
  final Curve curve;
  final CrossAxisAlignment crossAxisAlignment;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final count = children.length;

    return Column(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0 && spacing > 0) SizedBox(height: spacing),
          _RevealItem(
            animation: animation,
            interval: _intervalFor(i, count),
            slideDistance: slideDistance,
            curve: curve,
            child: children[i],
          ),
        ],
      ],
    );
  }

  Interval _intervalFor(int index, int count) {
    if (count <= 1) return const Interval(0, 1);
    final start = (index / count) * (1 - itemFraction);
    return Interval(start, (start + itemFraction).clamp(0.0, 1.0));
  }
}

class _RevealItem extends StatelessWidget {
  const _RevealItem({
    required this.animation,
    required this.interval,
    required this.slideDistance,
    required this.curve,
    required this.child,
  });

  final Animation<double> animation;
  final Interval interval;
  final double slideDistance;
  final Curve curve;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Interval(interval.begin, interval.end, curve: curve),
    );

    return AnimatedBuilder(
      animation: curved,
      child: child,
      builder: (context, child) => Opacity(
        opacity: curved.value.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, (1 - curved.value) * slideDistance),
          child: child,
        ),
      ),
    );
  }
}

/// Mixin that provides a [revealController] which starts automatically once
/// the *enclosing route's push transition* finishes, instead of as soon as
/// the widget builds. This is what lets a [StaggeredReveal] begin exactly
/// when a [Hero] flight settles: the flight and the route's push transition
/// share the same [Route.animation], so listening for that animation to
/// complete is the precise, non-guessed way to know "the Hero has arrived."
///
/// Requires the consuming `State` to also mix in a `TickerProvider`:
/// ```dart
/// class _FooScreenState extends State<FooScreen>
///     with SingleTickerProviderStateMixin, RouteEntranceReveal {
///   @override
///   Duration get revealDuration => const Duration(milliseconds: 700);
/// }
/// ```
mixin RouteEntranceReveal<T extends StatefulWidget> on State<T>, TickerProvider {
  late final AnimationController revealController = AnimationController(
    vsync: this,
    duration: revealDuration,
  );

  /// How long the staggered sequence itself takes once it starts, separate
  /// from however long the route took to push in.
  Duration get revealDuration => const Duration(milliseconds: 700);

  bool _revealArmed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_revealArmed) return;
    _revealArmed = true;

    final routeAnimation = ModalRoute.of(context)?.animation;
    if (routeAnimation == null || routeAnimation.isCompleted) {
      revealController.forward();
      return;
    }

    void onStatus(AnimationStatus status) {
      if (status != AnimationStatus.completed) return;
      routeAnimation.removeStatusListener(onStatus);
      if (mounted) revealController.forward();
    }

    routeAnimation.addStatusListener(onStatus);
  }

  @override
  void dispose() {
    revealController.dispose();
    super.dispose();
  }
}
