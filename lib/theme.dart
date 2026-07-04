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

/// iOS type ramp per Apple HIG (size / leading / tracking), rendered in
/// Inter as the closest bundled stand-in for SF Pro. "Emphasized" = w600.
class AppText {
  AppText._();

  static const _family = 'Inter';

  static TextStyle _style(
    double size,
    double leading,
    double tracking,
    FontWeight weight,
  ) =>
      TextStyle(
        fontFamily: _family,
        fontSize: size,
        height: leading / size,
        letterSpacing: tracking,
        fontWeight: weight,
        color: AppColors.ink,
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
}
