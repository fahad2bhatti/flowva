import 'package:flutter/material.dart';

/// Flowva color tokens — Atoms-inspired warm light design system.
///
/// Redesign (2026-12): warm cream canvas, white pebble cards, orange
/// gradient accent, charcoal ink. Legacy token names are kept so every
/// existing screen picks up the new palette automatically.
/// See docs/REDESIGN_ATOMS_STYLE.md.
class AppColors {
  AppColors._();

  // ── Canvas & surfaces ──────────────────────────────────────────────────
  static const Color background = Color(0xFFFBF6EE); // warm cream page
  static const Color surface = Color(0xFFFFFFFF); // cards / sheets
  static const Color card = Color(0xFFFFFFFF); // card background
  static const Color cardAlt = Color(0xFFFFF3E0); // soft peach section
  static const Color border = Color(0xFFEFE4D3); // warm hairline

  // ── Accent (orange gradient family) ────────────────────────────────────
  static const Color accent = Color(0xFFFF7A1A); // primary orange
  static const Color accentLight = Color(0xFFFFB03A); // amber (gradient start)
  static const Color accentSoft = Color(0xFFFFE7C7); // tinted chips/tiles

  /// Atoms-style hero gradient: amber → orange.
  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentLight, accent],
  );

  /// Soft peach gradient for banners / blobs.
  static const LinearGradient peachGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFE9C9), Color(0xFFFFD3A1)],
  );

  // ── Ink & text ─────────────────────────────────────────────────────────
  static const Color ink = Color(0xFF211D19); // dark sections, black pills
  static const Color textPrimary = Color(0xFF211D19);
  static const Color textSecondary = Color(0xFF7C7267);
  static const Color textMuted = Color(0xFFBCAE9D);
  static const Color onAccent = Color(0xFFFFFFFF); // text on orange/ink

  // ── Status ─────────────────────────────────────────────────────────────
  static const Color error = Color(0xFFE4573D);
  static const Color success = Color(0xFF3E9B4F);
  static const Color warning = Color(0xFFE8A13A);

  // ── Soft warm shadow (pebble cards) ────────────────────────────────────
  static List<BoxShadow> get softShadow => [
    BoxShadow(
      color: ink.withValues(alpha: 0.07),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];

  // ── Backward compatibility (legacy names used across the app) ──────────
  static const Color primary = accent;
  static const Color primaryBackground = background;
  static const Color primaryMuted = cardAlt;
  static const Color accentTeal = accent;
  static const Color accentElectricBlue = accent;
  static const Color secondaryAccent = accentLight;
}
