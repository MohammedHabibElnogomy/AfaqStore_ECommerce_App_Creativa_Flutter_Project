// lib/core/constants/app_text_styles.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Centralized text styles matching the `newui` Noire typography system:
/// - Headlines / Display / Prices: Outfit (w600, w700)
/// - Body / Labels / Captions: Hanken Grotesk (w400, w500, w600)
class AppTextStyles {
  AppTextStyles._();

  // ─── Display & Headlines (Outfit) ───────────────────────────────────────────
  static TextStyle displayLarge(BuildContext context) =>
      GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -0.5, height: 1.2);

  static TextStyle displayMedium(BuildContext context) =>
      GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.4, height: 1.25);

  static TextStyle headingLarge(BuildContext context) =>
      GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.3, height: 1.25);

  static TextStyle headingMedium(BuildContext context) =>
      GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600, letterSpacing: -0.2, height: 1.33);

  static TextStyle headingSmall(BuildContext context) =>
      GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: -0.1, height: 1.375);

  // ─── Body (Hanken Grotesk) ──────────────────────────────────────────────────
  static TextStyle bodyLarge(BuildContext context) =>
      GoogleFonts.hankenGrotesk(fontSize: 15, fontWeight: FontWeight.w500, height: 1.45);

  static TextStyle bodyMedium(BuildContext context) =>
      GoogleFonts.hankenGrotesk(fontSize: 14, fontWeight: FontWeight.w500, height: 1.43);

  static TextStyle bodySmall(BuildContext context) =>
      GoogleFonts.hankenGrotesk(fontSize: 12, fontWeight: FontWeight.w400, height: 1.33);

  // ─── Labels (Hanken Grotesk) ────────────────────────────────────────────────
  static TextStyle labelLarge(BuildContext context) =>
      GoogleFonts.hankenGrotesk(fontSize: 13, fontWeight: FontWeight.w600, height: 1.38);

  static TextStyle labelMedium(BuildContext context) =>
      GoogleFonts.hankenGrotesk(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.2, height: 1.17);

  static TextStyle labelSmall(BuildContext context) =>
      GoogleFonts.hankenGrotesk(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.3, height: 1.2);

  // ─── Price (Outfit) ─────────────────────────────────────────────────────────
  static TextStyle price(BuildContext context) =>
      GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700);

  static TextStyle priceLarge(BuildContext context) =>
      GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.3);

  // ─── Brand / Category Caption ───────────────────────────────────────────────
  static TextStyle brandLabel(BuildContext context) => GoogleFonts.hankenGrotesk(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.9,
      );

  // ─── Button (Outfit / Hanken Grotesk) ───────────────────────────────────────
  static TextStyle button(BuildContext context) =>
      GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 0.1);

  // ─── Nav Label ──────────────────────────────────────────────────────────────
  static TextStyle navLabel(BuildContext context) =>
      GoogleFonts.hankenGrotesk(fontSize: 11, fontWeight: FontWeight.w600);
}
