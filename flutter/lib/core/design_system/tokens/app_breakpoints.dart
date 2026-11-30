import 'package:flutter/widgets.dart';

/// Responsive breakpoints (§44). Kept to two simple tiers — phone and
/// wide (tablet/foldable-unfolded/desktop) — rather than a large matrix,
/// since Javidan's screens are mostly single-column reading surfaces that
/// need "does this deserve more columns" as their only real decision.
class AppBreakpoints {
  AppBreakpoints._();

  static const double wide = 600;

  static bool isWide(BuildContext context) => MediaQuery.sizeOf(context).width >= wide;

  /// A sensible grid column count for a given width, within [minColumns]
  /// and [maxColumns]. Used for list-to-grid screens like Memory and
  /// Archive so a tablet or unfolded foldable doesn't just show one very
  /// wide, sparse column (§44 — "do not simply stretch phone layouts").
  static int columnsFor(BuildContext context, {int minColumns = 1, int maxColumns = 4, double targetItemWidth = 260}) {
    final width = MediaQuery.sizeOf(context).width;
    final columns = (width / targetItemWidth).floor();
    return columns.clamp(minColumns, maxColumns);
  }
}
