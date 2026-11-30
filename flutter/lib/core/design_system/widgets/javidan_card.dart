import 'package:flutter/material.dart';
import '../tokens/app_spacing.dart';

/// The single shared card shell used across Home, Archive, and list screens
/// so cards never drift into per-screen bespoke styling (§43).
class JavidanCard extends StatelessWidget {
  const JavidanCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.md),
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final card = Card(child: Padding(padding: padding, child: child));
    if (onTap == null) return card;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: card,
    );
  }
}
