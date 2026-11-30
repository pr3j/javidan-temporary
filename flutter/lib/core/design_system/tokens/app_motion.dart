import 'package:flutter/animation.dart';

/// Motion tokens (§25). Everything in Javidan moves slowly and settles.
/// No springs, no bounce, no confetti. When in doubt, slow it down.
class AppMotion {
  AppMotion._();

  static const Duration quick = Duration(milliseconds: 180);
  static const Duration standard = Duration(milliseconds: 320);
  static const Duration slow = Duration(milliseconds: 560);
  static const Duration crossfade = Duration(milliseconds: 900);

  static const Curve settle = Curves.easeOutCubic;
  static const Curve gentle = Curves.easeInOutCubic;

  /// Respect the platform / user "reduce motion" preference. Callers should
  /// check this via MediaQuery.disableAnimationsOf(context) or the app's
  /// own reducedMotion setting and pass Duration.zero when true.
  static Duration respecting(Duration d, {required bool reducedMotion}) =>
      reducedMotion ? Duration.zero : d;
}
