import 'package:flutter/material.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/widgets/manuscript_ornament.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../shared/models/shahnameh_section.dart';

/// §13, §49: the day's reading, framed without pressure — no streaks,
/// no XP, just "today's reading" and how long it takes.
class ShahnamehPreviewCard extends StatelessWidget {
  const ShahnamehPreviewCard({super.key, required this.section, required this.onTap});

  final ShahnamehSection? section;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: isDark ? AppColors.dividerDark : AppColors.divider),
          color: isDark ? AppColors.nightSurfaceRaised : Colors.white.withValues(alpha: 0.5),
        ),
        child: Row(
          children: [
            const IlluminatedCorner(size: 26),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.shahnamehTodayReading, style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.outline)),
                  const SizedBox(height: 2),
                  Text(
                    section?.title.pick(locale) ?? l10n.shahnamehCaughtUp,
                    style: theme.textTheme.titleMedium,
                  ),
                  if (section != null)
                    Text(l10n.homeShahnamehMinutes(section!.estimatedMinutes), style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
                ],
              ),
            ),
            if (section != null) Icon(Icons.chevron_right, color: theme.colorScheme.outline),
          ],
        ),
      ),
    );
  }
}
