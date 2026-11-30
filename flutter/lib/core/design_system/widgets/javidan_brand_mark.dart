import 'package:flutter/material.dart';

/// Renders the real Javidan logo mark (the three-petal symbol) from the
/// bundled brand assets — automatically switching between the navy variant
/// (light backgrounds) and the cream variant (dark/navy backgrounds) based
/// on the current theme brightness.
///
/// This intentionally uses the actual designed artwork rather than a
/// hand-drawn approximation, so it always matches the real logo exactly.
class JavidanMark extends StatelessWidget {
  const JavidanMark({super.key, this.size = 48});

  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Image.asset(
      isDark ? 'assets/branding/mark_cream.png' : 'assets/branding/mark_navy.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      semanticLabel: 'Javidan',
    );
  }
}

/// Renders the real Javidan wordmark, choosing the Persian or Latin lockup
/// based on the current locale, and the navy/cream variant based on theme
/// brightness — same logic as [JavidanMark].
class JavidanWordmark extends StatelessWidget {
  const JavidanWordmark({super.key, this.height = 32});

  final double height;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isPersian = Localizations.localeOf(context).languageCode == 'fa';
    final script = isPersian ? 'fa' : 'en';
    final tone = isDark ? 'cream' : 'navy';
    return Image.asset(
      'assets/branding/wordmark_${script}_$tone.png',
      height: height,
      fit: BoxFit.contain,
      semanticLabel: 'Javidan',
    );
  }
}
