// lib/core/constants/app_colors.dart
import 'package:flutter/material.dart';

/// Central color palette for Afaq Store — Noire Coral-Violet design system.
/// Matches the design tokens defined in `newui/*/code.html`.
class AppColors {
  AppColors._();

  // ─── Brand / Coral-Violet Accents ───────────────────────────────────────────
  static const Color primary = Color(0xFF9333EA); // Violet primary
  static const Color primaryLight = Color(0xFFC084FC); // Violet light
  static const Color primaryDark = Color(0xFF7E22CE); // Violet deep
  static const Color secondary = Color(0xFFD13B34); // Coral
  static const Color coral = Color(0xFFD13B34);
  static const Color coralLight = Color(0xFFFF8A7A);
  static const Color violet = Color(0xFF7E22CE);
  static const Color violetLight = Color(0xFFC084FC);

  // ─── Brand Gradients ────────────────────────────────────────────────────────
  static const LinearGradient brandGradient = LinearGradient(
    colors: [coral, violet],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient brandGradientDiagonal = LinearGradient(
    colors: [coral, violet],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient promoDarkGradient = LinearGradient(
    colors: [Color(0xFF2D1924), Color(0xFF261736), Color(0xFF1D1826)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient promoAltGradient = LinearGradient(
    colors: [Color(0xFF1F1633), Color(0xFF2D1A3B), Color(0xFF191522)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient promoCoralGradient = LinearGradient(
    colors: [Color(0xFF33181C), Color(0xFF26172B), Color(0xFF1B1722)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ─── Dark Mode (Noire — exact `newui` tokens) ───────────────────────────────
  static const Color darkBackground = Color(0xFF121016); // surface
  static const Color darkSurfaceLow = Color(0xFF18151E); // surface-container-low
  static const Color darkSurface = Color(0xFF1F1B26); // surface-container
  static const Color darkCard = Color(0xFF1F1B26);
  static const Color darkSurfaceVariant = Color(0xFF282331); // surface-container-high
  static const Color darkOnBackground = Color(0xFFF8F7FA); // on-surface
  static const Color darkOnSurface = Color(0xFFF8F7FA);
  static const Color darkSubtitle = Color(0xFFB5AFC4); // on-surface-variant
  static const Color darkDivider = Color(0xFF352F42); // outline-variant
  static const Color darkBorder = Color(0xFF352F42);
  static const Color darkNavBar = Color(0xFF1A1621);
  static const Color darkCategoryInactive = Color(0xFF1F1B26);

  // ─── Light Mode (Cohesive Coral-Violet counterpart) ─────────────────────────
  static const Color lightBackground = Color(0xFFF7F5FA);
  static const Color lightSurfaceLow = Color(0xFFF2EFF7);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFECE8F4);
  static const Color lightOnBackground = Color(0xFF16131E);
  static const Color lightOnSurface = Color(0xFF16131E);
  static const Color lightSubtitle = Color(0xFF665F78);
  static const Color lightDivider = Color(0xFFE2DCEB);
  static const Color lightBorder = Color(0xFFE2DCEB);
  static const Color lightNavBar = Color(0xFFFFFFFF);
  static const Color lightCategoryInactive = Color(0xFFFFFFFF);

  // ─── Semantic & Text ────────────────────────────────────────────────────────
  static const Color textSecondary = Color(0xFFB5AFC4);
  static const Color error = Color(0xFFFF6B6B);
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFFBBF24);
  static const Color star = Color(0xFFFBBF24); // amber-star
  static const Color wishlistActive = Color(0xFFFF8A7A); // coral-light
  static const Color wishlistInactive = Color(0xFFB5AFC4);

  // ─── Theme-aware Helpers ────────────────────────────────────────────────────
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color bgOf(BuildContext context) =>
      isDark(context) ? darkBackground : lightBackground;

  static Color surfaceLowOf(BuildContext context) =>
      isDark(context) ? darkSurfaceLow : lightSurfaceLow;

  static Color cardOf(BuildContext context) =>
      isDark(context) ? darkSurface : lightSurface;

  static Color cardHighOf(BuildContext context) =>
      isDark(context) ? darkSurfaceVariant : lightSurfaceVariant;

  static Color borderOf(BuildContext context) =>
      isDark(context) ? darkBorder : lightBorder;

  static Color textOf(BuildContext context) =>
      isDark(context) ? darkOnSurface : lightOnSurface;

  static Color mutedOf(BuildContext context) =>
      isDark(context) ? darkSubtitle : lightSubtitle;

  static Color accentTextOf(BuildContext context) =>
      isDark(context) ? violetLight : violet;

  static Color dangerTextOf(BuildContext context) =>
      isDark(context) ? coralLight : coral;
}
