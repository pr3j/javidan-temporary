import 'package:flutter/material.dart';
import 'app_breakpoints.dart';

/// Wraps single-column content (a settings list, a search field and its
/// results) so it doesn't stretch edge-to-edge on a tablet or desktop
/// window. Not every screen benefits from a multi-column grid (§44) —
/// some are inherently a single reading column, and the "responsive"
/// treatment they need is a sensible max width, not more columns.
class ResponsiveCenteredContent extends StatelessWidget {
  const ResponsiveCenteredContent({super.key, required this.child, this.maxWidth = 640});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    if (!AppBreakpoints.isWide(context)) return child;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
