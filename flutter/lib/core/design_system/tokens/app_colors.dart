import 'package:flutter/material.dart';

/// Javidan color tokens.
///
/// Philosophy (see Executive Summary §23): six named tones, used sparingly.
/// Gold is an ACCENT, never a wash. Most of the interface should read as
/// quiet ink-on-parchment, with color reserved for meaning: today, evidence
/// status, a single call to action.
class AppColors {
  AppColors._();

  // --- Brand identity -----------------------------------------------------
  // Sampled directly from the official Javidan logo assets — do not adjust
  // these without checking against the source files in assets/branding/.
  // Every other navy/cream value below is intentionally derived from these
  // two so the app's palette stays visually locked to the real logo.

  /// The exact navy from the Javidan mark and app icon.
  static const Color brandNavy = Color(0xFF173A5E);

  /// The exact cream used for the mark when it sits on navy (dark surfaces,
  /// the app icon, reversed wordmark lockups).
  static const Color brandCream = Color(0xFFF1EBDD);

  // --- Core palette -----------------------------------------------------

  /// Near-black warm neutral. Primary text on light surfaces.
  static const Color ink = Color(0xFF1B1815);

  /// Warm ivory. Primary light-mode surface / manuscript page.
  static const Color parchment = Color(0xFFF6F0E4);

  /// Muted metallic gold. Accent only — dividers, ornament, small marks.
  static const Color burnishedGold = Color(0xFFB08D3E);

  /// Controlled historical accent — used for emphasis, never large fields.
  static const Color deepCrimson = Color(0xFF7A2E2E);

  /// Controlled secondary accent — links, today-markers, secondary actions.
  /// This IS brandNavy — kept as a separate semantic name because this one
  /// means "the UI's blue accent" while brandNavy means "the logo's blue".
  static const Color persianBlue = brandNavy;

  /// Neutral secondary text / borders / disabled states.
  static const Color stone = Color(0xFF8C8478);

  // --- Dark mode surfaces -------------------------------------------------
  // Dark mode is built directly on the brand navy from the app icon, rather
  // than an unrelated near-black — so the app and its own icon read as one
  // consistent object. Elevation is a simple 3-step scale off brandNavy.

  /// Darkest layer (scaffold background) — brandNavy, slightly darkened.
  static const Color nightInk = Color(0xFF153556);

  /// Standard surface — brandNavy exactly.
  static const Color nightSurface = brandNavy;

  /// Raised surface (cards, sheets) — brandNavy, lightened for elevation.
  static const Color nightSurfaceRaised = Color(0xFF335271);

  /// Primary text/mark color on dark surfaces — brandCream exactly.
  static const Color nightParchmentText = brandCream;

  static const Color nightGold = Color(0xFFC9A659);
  static const Color nightStone = Color(0xFFA79E90);

  // --- Evidence / provenance status colors --------------------------------
  // Used ONLY for the evidence badge system (§11, §54). Never decorative.

  static const Color evidenceAttested = Color(0xFF3B6E4F);
  static const Color evidenceProbable = Color(0xFF6E8C3B);
  static const Color evidenceTraditional = Color(0xFFB08D3E);
  static const Color evidenceReconstructed = Color(0xFF6E5B3B);
  static const Color evidenceDisputed = Color(0xFF7A2E2E);
  static const Color evidenceUnknown = Color(0xFF8C8478);

  // --- Semantic surfaces ---------------------------------------------------

  static const Color divider = Color(0x33B08D3E); // gold at low opacity
  static const Color dividerDark = Color(0x33C9A659);
  static const Color scrimLight = Color(0x1A1B1815);
  static const Color scrimDark = Color(0x33000000);
}
