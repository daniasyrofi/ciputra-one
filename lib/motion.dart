import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

/// Motion design tokens: one place that decides how *fast* and with what
/// *character* things move, so every surface animates in the same voice
/// instead of each widget inventing its own duration and curve.
class AppDuration {
  AppDuration._();

  /// Pressed-state feedback and checkbox flips: near-instant, still eased.
  static const instant = Duration(milliseconds: 120);

  /// The default for most UI state changes (color, size, cross-fades).
  static const quick = Duration(milliseconds: 200);
  static const base = Duration(milliseconds: 320);

  /// Page-level reveals and shared-element flights.
  static const slow = Duration(milliseconds: 480);
  static const deliberate = Duration(milliseconds: 640);
}

/// Named easing curves. Enter and exit are asymmetric on purpose: things
/// decelerate as they arrive (easeOut) and accelerate as they leave
/// (easeIn), which is what makes motion read as physical, not mechanical.
class AppCurve {
  AppCurve._();

  static const enter = Curves.easeOutCubic;
  static const exit = Curves.easeInCubic;

  /// Material 3 emphasized: a long, confident decelerate for hero moments.
  static const emphasized = Curves.easeInOutCubicEmphasized;

  /// Slight overshoot for elements that should feel springy on arrival.
  static const overshoot = Curves.easeOutBack;

  /// Fast-out, long-settle arrival for entrance choreography: the strong
  /// initial velocity reads as responsive while the long tail lands softly.
  /// The standard curve for staggered block entrances.
  static const arrive = Curves.easeOutQuart;
}

/// Physics presets for simulation-driven motion (press release, drag settle).
/// A spring settle feels alive in a way a fixed-duration curve never does,
/// because its timing follows velocity, not a stopwatch.
class AppSpring {
  AppSpring._();

  /// Quick, barely-bouncy: the default for press feedback.
  static const snappy = SpringDescription(mass: 1, stiffness: 380, damping: 24);

  /// Softer, more visible settle: for larger elements.
  static const gentle = SpringDescription(mass: 1, stiffness: 240, damping: 22);

  /// Pronounced bounce: for playful confirmations.
  static const bouncy = SpringDescription(mass: 1, stiffness: 320, damping: 16);
}

/// Semantic haptics. Naming the *intent* (selection, success) rather than the
/// raw impact weight keeps feedback consistent: every "pick one of several"
/// tap feels the same across the app, and retuning is a single edit here.
/// No-ops on platforms without a haptic engine (e.g. web), which is harmless.
enum AppHaptic { none, selection, light, medium, success }

void triggerHaptic(AppHaptic haptic) {
  switch (haptic) {
    case AppHaptic.none:
      break;
    case AppHaptic.selection:
      HapticFeedback.selectionClick();
    case AppHaptic.light:
      HapticFeedback.lightImpact();
    case AppHaptic.medium:
      HapticFeedback.mediumImpact();
    case AppHaptic.success:
      HapticFeedback.mediumImpact();
  }
}

/// The app's universal tap feedback. Material ink ripples are disabled
/// globally (they read as stock Android); this is the tactile, platform
/// neutral replacement: the child scales down under the finger and springs
/// back on release, with a haptic on a completed tap.
///
/// The spring back (not a fixed reverse) is the detail that sells it: the
/// release follows the finger's velocity and overshoots rest by a hair, so
/// it settles like a real button instead of snapping to a stop.
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.pressedScale = 0.96,
    this.haptic = AppHaptic.selection,
    this.behavior = HitTestBehavior.opaque,
    this.enabled = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// How far the child shrinks at full press. 0.96 is a subtle 4% dip;
  /// smaller, denser targets can go a touch deeper (0.94) for the same
  /// perceived travel.
  final double pressedScale;
  final AppHaptic haptic;
  final HitTestBehavior behavior;
  final bool enabled;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale>
    with SingleTickerProviderStateMixin {
  // Unbounded so the release spring can overshoot rest (value < 0), which
  // maps to a scale a hair above 1.0: the tiny pop that reads as physical.
  late final AnimationController _press = AnimationController.unbounded(
    vsync: this,
  );

  bool get _active =>
      widget.enabled && (widget.onTap != null || widget.onLongPress != null);

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  void _down(TapDownDetails _) {
    _press.animateTo(1, duration: AppDuration.instant, curve: AppCurve.enter);
  }

  void _release() {
    _press.animateWith(
      SpringSimulation(AppSpring.snappy, _press.value, 0, _press.velocity),
    );
  }

  void _tap() {
    triggerHaptic(widget.haptic);
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    if (!_active) return widget.child;

    return GestureDetector(
      behavior: widget.behavior,
      onTapDown: _down,
      onTapUp: (_) => _release(),
      onTapCancel: _release,
      onTap: widget.onTap == null ? null : _tap,
      onLongPress: widget.onLongPress == null
          ? null
          : () {
              triggerHaptic(AppHaptic.medium);
              widget.onLongPress!();
            },
      child: AnimatedBuilder(
        animation: _press,
        child: widget.child,
        builder: (context, child) {
          // Clamp the overshoot so the pop stays subtle.
          final t = _press.value.clamp(-0.3, 1.0);
          final scale = 1 - t * (1 - widget.pressedScale);
          return Transform.scale(scale: scale, child: child);
        },
      ),
    );
  }
}
