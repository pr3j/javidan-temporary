import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/providers.dart';
import '../../core/design_system/tokens/app_colors.dart';
import '../../core/design_system/tokens/app_motion.dart';
import '../../core/design_system/widgets/javidan_brand_mark.dart';

/// §42: opening the app should feel special, quiet, and brief. This is not
/// a marketing splash — it's a single breath before Today. Shows the real
/// Javidan mark and wordmark from the brand assets.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _init();
  }

  Future<void> _init() async {
    final prefs = await ref.read(localPrefsProvider.future);
    final reducedMotion = prefs.reducedMotion;
    if (reducedMotion) {
      _controller.value = 1.0;
    } else {
      unawaited(_controller.forward());
    }
    await Future.delayed(AppMotion.respecting(const Duration(milliseconds: 1100), reducedMotion: reducedMotion));
    if (mounted) context.go('/today');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? AppColors.nightInk : AppColors.parchment,
      body: Center(
        child: FadeTransition(
          opacity: _fade,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const JavidanMark(size: 56),
              const SizedBox(height: 20),
              const JavidanWordmark(height: 28),
            ],
          ),
        ),
      ),
    );
  }
}
