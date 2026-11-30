import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/design_system/tokens/app_spacing.dart';
import '../../core/design_system/widgets/app_states.dart';
import '../../core/design_system/widgets/evidence_badge.dart';
import '../../core/design_system/widgets/manuscript_ornament.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../shared/models/calendar_event.dart';

/// §17: festival / observance detail. Every field is optional and every
/// claim carries its own evidence status — the certainty of "the date" and
/// the certainty of "the meaning" are not assumed to be the same.
class EventDetailScreen extends ConsumerWidget {
  const EventDetailScreen({super.key, required this.eventId});
  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final eventAsync = ref.watch(calendarEventByIdProvider(eventId));

    return Scaffold(
      appBar: AppBar(),
      body: eventAsync.when(
        data: (event) => event == null
            ? Center(child: EmptyState(title: l10n.errorContentUnavailableTitle))
            : _EventBody(event: event),
        loading: () => const LoadingState(),
        error: (error, stack) => ErrorState(title: l10n.errorGenericTitle, onRetry: () => ref.invalidate(calendarEventByIdProvider(eventId))),
      ),
    );
  }
}

class _EventBody extends StatelessWidget {
  const _EventBody({required this.event});
  final CalendarEvent event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;

    Widget block(String title, String? body) {
      if (body == null || body.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(body, style: theme.textTheme.bodyLarge),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xxl),
      children: [
        Text(event.name.pick(locale), style: theme.textTheme.headlineMedium),
        if (event.dateRuleDisplay != null)
          Text(event.dateRuleDisplay!.pick(locale), style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline)),
        const SizedBox(height: AppSpacing.sm),
        EvidenceBadge(status: event.evidenceStatus),
        const SizedBox(height: AppSpacing.lg),
        const ManuscriptDivider(withMark: true),
        const SizedBox(height: AppSpacing.lg),
        block(l10n.eventMeaning, event.meaning?.pick(locale)),
        block(l10n.eventHistoricalBackground, event.historicalBackground?.pick(locale)),
        block(l10n.eventModernPractice, event.modernPractice?.pick(locale)),
        block(l10n.eventRegionalVariation, event.regionalVariation?.pick(locale)),
        if (event.sourceIds.isNotEmpty) ...[
          const ManuscriptDivider(withMark: true),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.eventSources, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            children: event.sourceIds
                .map((id) => ActionChip(label: Text(id), onPressed: () => context.push('/more/source/$id')))
                .toList(),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        OutlinedButton.icon(
          onPressed: () => context.push(
            '/more/contribute?category=calendar&topic=${Uri.encodeComponent(event.name.pick(locale))}',
          ),
          icon: const Icon(Icons.edit_note_outlined, size: 16),
          label: Text(l10n.contributeSuggestFromEvent),
        ),
      ],
    );
  }
}
