import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Flowva typography — Atoms-inspired.
///
/// Display headlines use a serif face (the Atoms look); body/UI text stays
/// in the app's sans ('Inter', falling back to the platform sans).
/// See docs/REDESIGN_ATOMS_STYLE.md.
class AppTextStyles {
  AppTextStyles._();

  static const String displayFont = 'serif';
  static const String bodyFont = 'Inter';

  /// Big hero statement, e.g. the Home greeting or Splash wordmark.
  static const TextStyle display = TextStyle(
    fontFamily: displayFont,
    fontSize: 34,
    height: 1.15,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  /// Serif screen headline.
  static const TextStyle headline = TextStyle(
    fontFamily: displayFont,
    fontSize: 26,
    height: 1.2,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  /// Serif card/section title.
  static const TextStyle headlineSmall = TextStyle(
    fontFamily: displayFont,
    fontSize: 20,
    height: 1.25,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  /// Sans section title.
  static const TextStyle title = TextStyle(
    fontFamily: bodyFont,
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  /// Body text.
  static const TextStyle body = TextStyle(
    fontFamily: bodyFont,
    fontSize: 14.5,
    height: 1.45,
    color: AppColors.textPrimary,
  );

  /// Secondary body / descriptions.
  static const TextStyle bodySecondary = TextStyle(
    fontFamily: bodyFont,
    fontSize: 13.5,
    height: 1.45,
    color: AppColors.textSecondary,
  );

  /// Small uppercase eyebrow label (Atoms uses these above headlines).
  static const TextStyle label = TextStyle(
    fontFamily: bodyFont,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.4,
    color: AppColors.textSecondary,
  );

  /// Big serif stat number (dashboard).
  static const TextStyle statNumber = TextStyle(
    fontFamily: displayFont,
    fontSize: 30,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
}
