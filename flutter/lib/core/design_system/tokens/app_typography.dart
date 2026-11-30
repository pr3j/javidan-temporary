import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography tokens.
///
/// IMPORTANT — read before shipping (§22 of the spec):
/// This file currently falls back to `google_fonts` at dev-time so the app
/// is usable immediately without you having to source font files first.
/// `google_fonts` fetches over the network and is NOT acceptable for a
/// genuinely offline-first, privacy-respecting release.
///
/// Before production:
///   1. Choose a licensed Persian typeface (Vazirmatn — SIL OFL — is a
///      strong, free starting point, but confirm licensing yourself).
///   2. Choose a licensed literary Latin typeface for the Shahnameh reader,
///      and a clean UI Latin face for English/German chrome.
///   3. Bundle the font files under assets/fonts/ and declare them in
///      pubspec.yaml (see the commented block there).
///   4. Replace the GoogleFonts.* calls below with TextStyle(fontFamily: ...).
class AppTypography {
  AppTypography._();

  /// UI typeface for Persian script (nav labels, body copy, chips).
  static TextStyle _fa(TextStyle base) =>
      GoogleFonts.vazirmatn(textStyle: base);

  /// UI typeface for Latin script (English / German chrome).
  static TextStyle _latin(TextStyle base) => GoogleFonts.inter(textStyle: base);

  /// Literary typeface reserved for the Shahnameh reader body text.
  /// Deliberately distinct from UI chrome — the text is the hero (§12).
  ///
  /// Using Noto Naskh Arabic as the dev-time Persian literary fallback —
  /// a widely-used, reliable choice for Perso-Arabic script in Flutter.
  /// A proper Nastaliq calligraphic face (the traditional style for
  /// Persian poetry manuscripts, closer to the Shahnameh's visual
  /// heritage) is a strong candidate to source and bundle for release —
  /// see the licensing note at the top of this file.
  static TextStyle literary(TextStyle base, {required bool isPersian}) =>
      isPersian
          ? GoogleFonts.notoNaskhArabic(textStyle: base)
          : GoogleFonts.literata(textStyle: base);

  static TextTheme textTheme({required bool isPersian, required Color color}) {
    final wrap = isPersian ? _fa : _latin;
    final base = TextTheme(
      displayLarge: TextStyle(fontSize: 40, height: 1.25, fontWeight: FontWeight.w600, color: color, letterSpacing: -0.5),
      displayMedium: TextStyle(fontSize: 32, height: 1.28, fontWeight: FontWeight.w600, color: color),
      headlineLarge: TextStyle(fontSize: 26, height: 1.3, fontWeight: FontWeight.w600, color: color),
      headlineMedium: TextStyle(fontSize: 22, height: 1.32, fontWeight: FontWeight.w600, color: color),
      titleLarge: TextStyle(fontSize: 19, height: 1.35, fontWeight: FontWeight.w600, color: color),
      titleMedium: TextStyle(fontSize: 16, height: 1.4, fontWeight: FontWeight.w600, color: color),
      bodyLarge: TextStyle(fontSize: 17, height: 1.6, fontWeight: FontWeight.w400, color: color),
      bodyMedium: TextStyle(fontSize: 15, height: 1.55, fontWeight: FontWeight.w400, color: color),
      bodySmall: TextStyle(fontSize: 13, height: 1.5, fontWeight: FontWeight.w400, color: color),
      labelLarge: TextStyle(fontSize: 14, height: 1.3, fontWeight: FontWeight.w600, color: color, letterSpacing: 0.2),
      labelMedium: TextStyle(fontSize: 12, height: 1.3, fontWeight: FontWeight.w600, color: color, letterSpacing: 0.4),
      labelSmall: TextStyle(fontSize: 11, height: 1.3, fontWeight: FontWeight.w500, color: color, letterSpacing: 0.4),
    );

    return TextTheme(
      displayLarge: wrap(base.displayLarge!),
      displayMedium: wrap(base.displayMedium!),
      headlineLarge: wrap(base.headlineLarge!),
      headlineMedium: wrap(base.headlineMedium!),
      titleLarge: wrap(base.titleLarge!),
      titleMedium: wrap(base.titleMedium!),
      bodyLarge: wrap(base.bodyLarge!),
      bodyMedium: wrap(base.bodyMedium!),
      bodySmall: wrap(base.bodySmall!),
      labelLarge: wrap(base.labelLarge!),
      labelMedium: wrap(base.labelMedium!),
      labelSmall: wrap(base.labelSmall!),
    );
  }
}
