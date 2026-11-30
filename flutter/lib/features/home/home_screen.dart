import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/design_system/tokens/app_spacing.dart';
import '../../core/design_system/widgets/app_states.dart';
import '../../core/design_system/widgets/javidan_brand_mark.dart';
import '../../core/design_system/widgets/section_header.dart';
import '../../core/localization/generated/app_localizations.dart';
import 'widgets/calendar_preview_card.dart';
import 'widgets/shahnameh_preview_card.dart';
import 'widgets/today_person_card.dart';

/// §8, §42, §49. The home screen breathes: today's remembrance first,
/// then the day's Shahnameh reading, then a quiet calendar touchpoint,
/// then an invitation to explore. No dashboard, no card grid.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final todayPerson = ref.watch(todayPersonProvider);
    final nextSection = ref.watch(nextShahnamehSectionProvider);
    final defaultSystem = ref.watch(calendarSystemsProvider);
    final reducedMotion = ref.watch(reducedMotionControllerProvider);

    // Kicks off a background sync; screens simply re-read providers when it
    // completes and invalidates them. We deliberately don't gate the UI on
    // this — cached content is shown immediately (§6).
    ref.watch(syncResultProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const JavidanMark(size: 24),
            const SizedBox(width: AppSpacing.xs),
            Text(l10n.appName),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(syncResultProvider);
          await ref.read(syncResultProvider.future);
          ref.invalidate(todayPersonProvider);
          ref.invalidate(nextShahnamehSectionProvider);
          ref.invalidate(calendarSystemsProvider);
        },
        child: ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
          children: [
            const SizedBox(height: AppSpacing.sm),
            SectionHeader(title: l10n.homeTodaySectionTitle),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: todayPerson.when(
                data: (person) => person == null
                    ? EmptyState(title: l10n.errorContentUnavailableTitle, message: l10n.errorContentUnavailableMessage)
                    : TodayPersonCard(
                        person: person,
                        reducedMotion: reducedMotion,
                        onTap: () => context.push('/memory/person/${person.id}'),
                      ),
                loading: () => const LoadingState(),
                error: (error, stack) => ErrorState(
                  title: l10n.errorGenericTitle,
                  onRetry: () => ref.invalidate(todayPersonProvider),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SectionHeader(title: l10n.homeShahnamehSectionTitle),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: nextSection.when(
                data: (section) => ShahnamehPreviewCard(
                  section: section,
                  onTap: () {
                    if (section != null) context.push('/shahnameh/reader/${section.id}');
                  },
                ),
                loading: () => const LoadingState(),
                error: (error, stack) => ErrorState(title: l10n.errorGenericTitle, onRetry: () => ref.invalidate(nextShahnamehSectionProvider)),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SectionHeader(title: l10n.homeCalendarSectionTitle),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: defaultSystem.when(
                data: (systems) => CalendarPreviewCard(
                  defaultSystem: systems.isEmpty ? null : systems.firstWhere((s) => s.isDefault, orElse: () => systems.first),
                  onTap: () => context.go('/calendar'),
                ),
                loading: () => const LoadingState(),
                error: (error, stack) => ErrorState(title: l10n.errorGenericTitle, onRetry: () => ref.invalidate(calendarSystemsProvider)),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: OutlinedButton.icon(
                onPressed: () => context.go('/archive'),
                icon: const Icon(Icons.public_outlined, size: 18),
                label: Text(l10n.homeExploreArchive),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
