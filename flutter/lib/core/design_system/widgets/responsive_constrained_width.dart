import 'package:flutter/material.dart';

/// Wraps list-style content (settings, forms, simple detail pages) so it
/// doesn't stretch edge-to-edge on a tablet. Below [maxWidth] this is a
/// no-op; at or above it, the content is centered in a column of
/// [maxWidth], which is the common, low-risk "tablet layout" treatment
/// for screens that are a single column of controls rather than a
/// browsable list-plus-detail pair (see PersonListScreen and
/// CalendarScreen for the master-detail treatment those get instead).
class ResponsiveConstrainedWidth extends StatelessWidget {
  const ResponsiveConstrainedWidth({super.key, required this.child, this.maxWidth = 640});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width < maxWidth) return child;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
