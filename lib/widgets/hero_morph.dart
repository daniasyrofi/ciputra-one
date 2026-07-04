import 'package:flutter/material.dart';

/// A design-system primitive for shared-element transitions where the
/// source and destination also differ in corner radius, e.g. a rounded
/// grid card morphing into a full-bleed detail header.
///
/// Plain [Hero] interpolates position and size but not the child's own
/// decoration, so a rounded card flying into a square header normally
/// snaps its corners instantly at the start of the flight. [HeroMorph]
/// fixes that by animating the radius itself across the flight, so the
/// shape reads as one continuous morph instead of a resize plus a cut.
///
/// Usage: wrap the *same visual content* with a [HeroMorph] using the same
/// [tag] on both ends, giving each end its own resting [radius].
class HeroMorph extends StatelessWidget {
  const HeroMorph({
    super.key,
    required this.tag,
    required this.child,
    this.radius = 0,
    this.curve = Curves.easeOutCubic,
  });

  final Object tag;
  final Widget child;
  final double radius;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: tag,
      flightShuttleBuilder: _buildFlight,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: child,
      ),
    );
  }

  Widget _buildFlight(
    BuildContext flightContext,
    Animation<double> animation,
    HeroFlightDirection direction,
    BuildContext fromHeroContext,
    BuildContext toHeroContext,
  ) {
    final fromClip = (fromHeroContext.widget as Hero).child as ClipRRect;
    final toClip = (toHeroContext.widget as Hero).child as ClipRRect;
    final isPush = direction == HeroFlightDirection.push;

    final beginRadius = (isPush ? fromClip : toClip).borderRadius as BorderRadius;
    final endRadius = (isPush ? toClip : fromClip).borderRadius as BorderRadius;
    final content = (isPush ? toClip : fromClip).child!;
    final curved = CurvedAnimation(parent: animation, curve: curve);

    return AnimatedBuilder(
      animation: curved,
      child: content,
      builder: (context, child) => ClipRRect(
        borderRadius: BorderRadius.lerp(beginRadius, endRadius, curved.value)!,
        child: child,
      ),
    );
  }
}
