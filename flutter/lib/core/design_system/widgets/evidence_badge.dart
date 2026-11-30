import 'package:flutter/material.dart';
import '../../../shared/models/evidence.dart';
import '../tokens/app_spacing.dart';

/// A small, honest badge communicating how certain a piece of content is.
/// Used on person pages, festival detail pages, and anywhere a claim from
/// the research archive is displayed (§11, §54).
///
/// Tapping it explains what the classification means — scholarly caution
/// made legible, not hidden in a tooltip nobody finds.
class EvidenceBadge extends StatelessWidget {
  const EvidenceBadge({
    super.key,
    required this.status,
    this.label,
    this.description,
    this.dense = false,
  });

  final EvidenceStatus status;

  /// Localized label. Falls back to English if not supplied by the caller.
  final String? label;

  /// Localized description shown in the explanation sheet.
  final String? description;

  final bool dense;

  void _explain(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: status.color(context), shape: BoxShape.circle),
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(label ?? status.fallbackLabel(), style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              description ?? status.fallbackDescription(),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = status.color(context);
    return InkWell(
      onTap: () => _explain(context),
      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: dense ? AppSpacing.xs : AppSpacing.sm, vertical: 4),
        decoration: BoxDecoration(
          border: Border.all(color: color.withValues(alpha: 0.5)),
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Text(
              label ?? status.fallbackLabel(),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
