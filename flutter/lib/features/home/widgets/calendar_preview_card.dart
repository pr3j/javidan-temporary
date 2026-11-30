import 'package:flutter/material.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../shared/models/calendar_system.dart';

/// §15-16, §49: a quiet cultural-calendar touchpoint on Home. Deliberately
/// does not assert "today's festival" — matching a Gregorian date to a
/// festival correctly depends on the calendar-system research document
/// (§15) and must not be approximated here. Instead this invites the
/// person into the Calendar tab, which does the real work.
class CalendarPreviewCard extends StatelessWidget {
  const CalendarPreviewCard({super.key, required this.defaultSystem, required this.onTap});

  final CalendarSystem? defaultSystem;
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
            Icon(Icons.calendar_month_outlined, color: theme.colorScheme.secondary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.homeCalendarSectionTitle, style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.outline)),
                  const SizedBox(height: 2),
                  Text(
                    defaultSystem?.name.pick(locale) ?? l10n.calendarTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: theme.colorScheme.outline),
          ],
        ),
      ),
    );
  }
}
