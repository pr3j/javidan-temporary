import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/design_system/tokens/app_spacing.dart';
import '../../core/design_system/widgets/app_states.dart';
import '../../core/localization/generated/app_localizations.dart';

/// A single day's cultural context. `isoDate` is the Gregorian anchor used
/// to look up what's cached locally for that date; actual multi-calendar
/// date resolution lives in the content archive, not here (§15).
class CalendarDayScreen extends ConsumerWidget {
  const CalendarDayScreen({super.key, required this.isoDate});
  final String isoDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final eventsAsync = ref.watch(calendarEventsProvider(null));

    return Scaffold(
      appBar: AppBar(title: Text(isoDate)),
      body: eventsAsync.when(
        data: (events) => events.isEmpty
            ? EmptyState(title: l10n.errorContentUnavailableTitle)
            : ListView(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                children: events
                    .map((e) => ListTile(
                          title: Text(e.name.pick(locale)),
                          onTap: () => context.push('/calendar/event/${e.id}'),
                        ))
                    .toList(),
              ),
        loading: () => const LoadingState(),
        error: (error, stack) => ErrorState(title: l10n.errorGenericTitle),
      ),
    );
  }
}
