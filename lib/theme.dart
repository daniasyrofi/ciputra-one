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
}

/// iOS type ramp used across the design. SF Pro weight 590 maps to w600.
class AppText {
  AppText._();

  static const caption2 = TextStyle(
      fontSize: 11, height: 13 / 11, letterSpacing: 0.06, color: AppColors.ink);
  static const caption2Em = TextStyle(
      fontSize: 11,
      height: 13 / 11,
      letterSpacing: 0.06,
      fontWeight: FontWeight.w600,
      color: AppColors.ink);
  static const caption1 = TextStyle(
      fontSize: 12, height: 16 / 12, color: AppColors.ink);
  static const caption1Em = TextStyle(
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w600,
      color: AppColors.ink);
  static const footnote = TextStyle(
      fontSize: 13,
      height: 18 / 13,
      letterSpacing: -0.08,
      color: AppColors.ink);
  static const footnoteEm = TextStyle(
      fontSize: 13,
      height: 18 / 13,
      letterSpacing: -0.08,
      fontWeight: FontWeight.w600,
      color: AppColors.ink);
  static const subheadEm = TextStyle(
      fontSize: 15,
      height: 20 / 15,
      letterSpacing: -0.23,
      fontWeight: FontWeight.w600,
      color: AppColors.ink);
  static const body = TextStyle(
      fontSize: 17,
      height: 22 / 17,
      letterSpacing: -0.43,
      color: AppColors.ink);
  static const headline = TextStyle(
      fontSize: 17,
      height: 22 / 17,
      letterSpacing: -0.43,
      fontWeight: FontWeight.w600,
      color: AppColors.ink);
  static const title3Em = TextStyle(
      fontSize: 20,
      height: 25 / 20,
      letterSpacing: -0.45,
      fontWeight: FontWeight.w600,
      color: AppColors.cardInk);
  static const title2 = TextStyle(
      fontSize: 22,
      height: 28 / 22,
      letterSpacing: -0.26,
      color: AppColors.ink);
}
