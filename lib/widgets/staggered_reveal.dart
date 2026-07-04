import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../motion.dart';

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
    this.blurSigma = 0,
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

  /// When above zero, items materialize: they start softly blurred and
  /// sharpen as they fade in. Paired with a small [slideDistance], this is
  /// the reference-grade "content condenses into place" look, calmer than
  /// a plain slide because nothing travels far.
  final double blurSigma;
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
            blurSigma: blurSigma,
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
    required this.blurSigma,
    required this.curve,
    required this.child,
  });

  final Animation<double> animation;
  final Interval interval;
  final double slideDistance;
  final double blurSigma;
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
      builder: (context, child) {
        final v = curved.value.clamp(0.0, 1.0);
        Widget content = Transform.translate(
          offset: Offset(0, (1 - curved.value) * slideDistance),
          child: child,
        );
        // Sharpen as the item arrives. Skipped entirely near rest so the
        // settled tree pays no filter cost.
        final sigma = blurSigma * (1 - v);
        if (sigma > 0.1) {
          content = ImageFiltered(
            imageFilter: ImageFilter.blur(
              sigmaX: sigma,
              sigmaY: sigma,
              tileMode: TileMode.decal,
            ),
            child: content,
          );
        }
        return Opacity(opacity: v, child: content);
      },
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
mixin RouteEntranceReveal<T extends StatefulWidget>
    on State<T>, TickerProvider {
  late final AnimationController revealController = AnimationController(
    vsync: this,
    duration: revealDuration,
  );

  /// How long the staggered sequence itself takes once it starts, separate
  /// from however long the route took to push in.
  Duration get revealDuration => const Duration(milliseconds: 700);

  /// Quiet beat between the route settling and the reveal starting.
  /// Reference-grade apps hold a short stillness after the hero lands
  /// before content materializes; it makes the arrival feel intentional
  /// instead of hurried.
  Duration get revealDelay => Duration.zero;

  bool _revealArmed = false;

  void _startReveal() {
    if (!mounted) return;
    if (revealDelay == Duration.zero) {
      revealController.forward();
      return;
    }
    Future<void>.delayed(revealDelay).then((_) {
      if (mounted) revealController.forward();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_revealArmed) return;
    _revealArmed = true;

    // Accessibility: with the platform reduce-motion setting on, content
    // simply appears settled instead of animating in.
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      revealController.value = 1;
      return;
    }

    final routeAnimation = ModalRoute.of(context)?.animation;
    if (routeAnimation == null || routeAnimation.isCompleted) {
      _startReveal();
      return;
    }

    void onStatus(AnimationStatus status) {
      if (status != AnimationStatus.completed) return;
      routeAnimation.removeStatusListener(onStatus);
      _startReveal();
    }

    routeAnimation.addStatusListener(onStatus);
  }

  @override
  void dispose() {
    revealController.dispose();
    super.dispose();
  }
}

/// Self-driving variant of [StaggeredReveal] for page-level entrances:
/// blocks fade and rise in document order, each block's start separated
/// from the previous one by [step] of real time. That separating delay is
/// what makes a page read as built top-to-bottom, one deliberate beat at
/// a time, instead of popping in as a single frame.
///
/// Owns its controller and plays exactly once, right after the first
/// frame. Timing defaults follow common motion guidance: 50-80ms
/// separation between blocks, 300-500ms per block, strong deceleration,
/// whole choreography under ~800ms.
///
/// Respects the platform reduce-motion setting by snapping straight to
/// the settled state.
class EntranceChoreography extends StatefulWidget {
  const EntranceChoreography({
    super.key,
    required this.children,
    this.step = const Duration(milliseconds: 70),
    this.blockDuration = const Duration(milliseconds: 430),
    this.slideDistance = 8,
    this.blurSigma = 5,
    this.curve = AppCurve.arrive,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
  });

  final List<Widget> children;

  /// Delay separating consecutive blocks' starts. Blocks overlap: each
  /// one starts while the previous is still settling, which reads as one
  /// cascade rather than a queue of separate animations.
  final Duration step;

  /// How long each individual block's own fade + rise takes.
  final Duration blockDuration;

  /// Small on purpose: reference-grade entrances materialize content
  /// nearly in place (a short rise plus [blurSigma] sharpening) instead of
  /// sliding it in from a distance.
  final double slideDistance;

  /// Blocks start softly blurred and sharpen as they arrive.
  final double blurSigma;
  final Curve curve;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  State<EntranceChoreography> createState() => _EntranceChoreographyState();
}

class _EntranceChoreographyState extends State<EntranceChoreography>
    with SingleTickerProviderStateMixin {
  // One-shot: total duration is fixed from the mount-time child count.
  // Children swapped in later render settled; the intro never re-runs.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration:
        widget.step * (widget.children.length - 1).clamp(0, 1 << 20) +
        widget.blockDuration,
  );

  @override
  void initState() {
    super.initState();
    // Start after the first frame so the choreography reveals a laid-out
    // page rather than racing the initial build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _controller.status == AnimationStatus.dismissed) {
        _controller.forward();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Interval _intervalFor(int index) {
    final total = _controller.duration!.inMilliseconds;
    if (total <= 0) return const Interval(0, 1);
    final start = widget.step.inMilliseconds * index;
    final end = start + widget.blockDuration.inMilliseconds;
    return Interval(
      (start / total).clamp(0.0, 1.0),
      (end / total).clamp(0.0, 1.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: widget.crossAxisAlignment,
      children: [
        for (var i = 0; i < widget.children.length; i++)
          _RevealItem(
            animation: _controller,
            interval: _intervalFor(i),
            slideDistance: widget.slideDistance,
            blurSigma: widget.blurSigma,
            curve: widget.curve,
            child: widget.children[i],
          ),
      ],
    );
  }
}
