import 'package:flutter/material.dart';

/// Design tokens lifted from the Figma "Ciputra" file (node 2-957).
class AppColors {
  AppColors._();

  static const ink = Color(0xFF151C19);
  static const teal = Color(0xFF015261);
  static const heroTeal = Color(0xFF015057);
  static const navy = Color(0xFF203365);
  static const deepTeal = Color(0xFF082F36);
  static const red = Color(0xFFFF5251);
  static const surface = Color(0xFFF9FAFA);
  static const heroSurface = Color(0xFFE5EDEF);
  static const line = Color(0xFFE1E6E4);
  static const secondary = Color(0xFF39423E);
  static const gray = Color(0xFF434843);
  static const cardInk = Color(0xFF1C1B1B);
  static const priceInk = Color(0xFF061B0E);
  static const green = Color(0xFF1B7A45);
  static const greenSoft = Color(0xFFDDF3E4);
}

/// 4pt spacing grid. Screen gutter is 20 (from the Figma frame).
class AppSpace {
  AppSpace._();

  static const gutter = 20.0;
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
}

/// Corner-radius scale. One ramp instead of magic numbers (8, 10, 12, 16,
/// 24, 28) sprinkled across widgets, so shapes stay in a consistent family
/// and a global "rounder / sharper" retune is a single edit here.
class AppRadius {
  AppRadius._();

  static const sm = 10.0;
  static const md = 14.0;
  static const lg = 18.0;
  static const xl = 24.0;
  static const xxl = 28.0;
  static const pill = 999.0;
}

/// Soft, layered elevation. Two low-alpha shadows (a wide ambient plus a
/// tight contact shadow), cool-tinted rather than pure black, so cards lift
/// off the surface the way premium apps do, without a hard grey drop shadow.
class AppShadow {
  AppShadow._();

  // A cool slate tint reads as depth; pure black reads as a sticker.
  static const _tint = Color(0xFF101828);

  /// Resting cards and tiles.
  static final card = [
    BoxShadow(
        color: _tint.withValues(alpha: 0.04),
        blurRadius: 16,
        offset: const Offset(0, 8)),
    BoxShadow(
        color: _tint.withValues(alpha: 0.03),
        blurRadius: 4,
        offset: const Offset(0, 2)),
  ];

  /// Floating actions and anything that reads as lifted above the page.
  static final raised = [
    BoxShadow(
        color: _tint.withValues(alpha: 0.10),
        blurRadius: 24,
        offset: const Offset(0, 12)),
    BoxShadow(
        color: _tint.withValues(alpha: 0.06),
        blurRadius: 6,
        offset: const Offset(0, 3)),
  ];

  /// Sheets, popovers, and overlays that sit on top of everything.
  static final overlay = [
    BoxShadow(
        color: _tint.withValues(alpha: 0.12),
        blurRadius: 40,
        offset: const Offset(0, 20)),
  ];
}

/// iOS type ramp per Apple HIG (size / leading / tracking), rendered in
/// SF Pro itself, the typeface those tracking values are specified for.
/// "Emphasized" = w600.
class AppText {
  AppText._();

  static const _text = 'SF Pro Text';
  static const _display = 'SF Pro Display';

  static TextStyle _style(
    double size,
    double leading,
    double tracking,
    FontWeight weight,
  ) =>
      TextStyle(
        // SF Pro switches optical size at 20pt, Apple's own rule: Text
        // below it, Display at and above it.
        fontFamily: size >= 20 ? _display : _text,
        fontSize: size,
        height: leading / size,
        letterSpacing: tracking,
        fontWeight: weight,
        color: AppColors.ink,
        // Center text in its line box; the Flutter default distribution
        // hangs UI text slightly high inside pills and buttons.
        leadingDistribution: TextLeadingDistribution.even,
      );

  static final caption2 = _style(11, 13, 0.06, FontWeight.w400);
  static final caption2Em = _style(11, 13, 0.06, FontWeight.w600);
  static final caption1 = _style(12, 16, 0, FontWeight.w400);
  static final caption1Em = _style(12, 16, 0, FontWeight.w600);
  static final footnote = _style(13, 18, -0.08, FontWeight.w400);
  static final footnoteEm = _style(13, 18, -0.08, FontWeight.w600);
  static final subhead = _style(15, 20, -0.24, FontWeight.w400);
  static final subheadEm = _style(15, 20, -0.24, FontWeight.w600);
  static final body = _style(17, 22, -0.41, FontWeight.w400);
  static final headline = _style(17, 22, -0.41, FontWeight.w600);
  static final title3 = _style(20, 25, -0.38, FontWeight.w400);
  static final title3Em = _style(20, 25, -0.38, FontWeight.w600)
      .copyWith(color: AppColors.cardInk);
  static final title2 = _style(22, 28, -0.26, FontWeight.w400);
  static final title2Em = _style(22, 28, -0.26, FontWeight.w600);

  // Display tier: confident, tightly-tracked, bold. Reserved for the few
  // hero moments (a unit name, a headline number) where the type itself
  // should carry weight. Tracking tightens as size grows, the way optical
  // type does, so large text reads as crafted rather than just scaled up.
  static final title1 = _style(26, 32, -0.4, FontWeight.w700);
  static final largeTitle = _style(28, 34, -0.42, FontWeight.w700);
  static final display = _style(32, 38, -0.5, FontWeight.w700);

  /// All-caps microcopy: section eyebrows, status badges. Uppercase set at
  /// small sizes always takes positive tracking (+5-6%) to stay legible;
  /// caps are drawn to sit next to lowercase, not each other.
  static final label = _style(11, 13, 0.66, FontWeight.w600);

  /// Money and other figures that update in place: tabular (fixed-width)
  /// numerals so digits align and never jiggle as values change.
  static final amount = _style(24, 30, -0.3, FontWeight.w700).copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}
