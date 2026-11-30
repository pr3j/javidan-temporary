import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/design_system/tokens/app_breakpoints.dart';
import '../../core/design_system/tokens/app_spacing.dart';
import '../../core/design_system/widgets/app_states.dart';
import '../../core/design_system/widgets/evidence_badge.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../shared/models/calendar_event.dart';
import '../../shared/models/calendar_system.dart';
import 'event_detail_screen.dart';

/// §15-16, §44: a cultural calendar, not a generic Google-Calendar clone.
/// Preserves distinct calendar systems rather than collapsing them into
/// one generic "Persian calendar" — the system picker is a first-class
/// control, not an afterthought.
///
/// On a phone, the event list pushes into the detail route on tap. On a
/// tablet or unfolded foldable, it becomes a master-detail split: the
/// list on the left, the selected event's detail inline on the right,
/// using the same [EventDetailScreen] embedded directly. As with the
/// Memory screen's equivalent, selection in wide mode does not change
/// the URL or create a back-stack entry — deep links to a specific event
/// still push normally on any screen size.
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  String? _selectedSystemId;
  String? _selectedEventId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final systemsAsync = ref.watch(calendarSystemsProvider);
    final isWide = AppBreakpoints.isWide(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.calendarTitle)),
      body: systemsAsync.when(
        data: (systems) {
          if (systems.isEmpty) {
            return EmptyState(title: l10n.errorContentUnavailableTitle, message: l10n.errorContentUnavailableMessage);
          }
          final activeSystem = systems.firstWhere(
            (s) => s.id == (_selectedSystemId ?? systems.firstWhere((s) => s.isDefault, orElse: () => systems.first).id),
            orElse: () => systems.first,
          );
          final eventsAsync = ref.watch(calendarEventsProvider(activeSystem.id));

          return Column(
            children: [
              if (systems.length > 1)
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _SystemPicker(
                      systems: systems,
                      selected: activeSystem,
                      locale: locale,
                      onSelected: (s) => setState(() {
                        _selectedSystemId = s.id;
                        _selectedEventId = null; // stale selection from the old system
                      }),
                    ),
                  ),
                ),
              Expanded(
                child: eventsAsync.when(
                  data: (events) {
                    if (events.isEmpty) {
                      return EmptyState(title: l10n.errorContentUnavailableTitle, message: l10n.errorContentUnavailableMessage);
                    }

                    if (!isWide) {
                      return _EventList(
                        events: events,
                        locale: locale,
                        onSelect: (id) => context.push('/calendar/event/$id'),
                      );
                    }

                    return Row(
                      children: [
                        SizedBox(
                          width: 360,
                          child: _EventList(
                            events: events,
                            locale: locale,
                            selectedId: _selectedEventId,
                            onSelect: (id) => setState(() => _selectedEventId = id),
                          ),
                        ),
                        const VerticalDivider(width: 1),
                        Expanded(
                          child: _selectedEventId == null
                              ? EmptyState(title: l10n.masterDetailSelectTitle, message: l10n.masterDetailSelectEventMessage)
                              : EventDetailScreen(key: ValueKey(_selectedEventId), eventId: _selectedEventId!),
                        ),
                      ],
                    );
                  },
                  loading: () => const LoadingState(),
                  error: (error, stack) => ErrorState(title: l10n.errorGenericTitle, onRetry: () => ref.invalidate(calendarEventsProvider(activeSystem.id))),
                ),
              ),
            ],
          );
        },
        loading: () => const LoadingState(),
        error: (error, stack) => ErrorState(title: l10n.errorGenericTitle, onRetry: () => ref.invalidate(calendarSystemsProvider)),
      ),
    );
  }
}

class _EventList extends StatelessWidget {
  const _EventList({required this.events, required this.locale, required this.onSelect, this.selectedId});
  final List<CalendarEvent> events;
  final String locale;
  final ValueChanged<String> onSelect;
  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      itemCount: events.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final event = events[index];
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          title: Text(event.name.pick(locale)),
          subtitle: event.dateRuleDisplay != null ? Text(event.dateRuleDisplay!.pick(locale)) : null,
          trailing: EvidenceBadge(status: event.evidenceStatus, dense: true),
          selected: event.id == selectedId,
          selectedTileColor: theme.colorScheme.secondary.withValues(alpha: 0.08),
          onTap: () => onSelect(event.id),
        );
      },
    );
  }
}

class _SystemPicker extends StatelessWidget {
  const _SystemPicker({required this.systems, required this.selected, required this.locale, required this.onSelected});
  final List<CalendarSystem> systems;
  final CalendarSystem selected;
  final String locale;
  final ValueChanged<CalendarSystem> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return InputDecorator(
      decoration: InputDecoration(
        labelText: l10n.calendarSystemLabel,
        border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusMd))),
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<CalendarSystem>(
          value: selected,
          isDense: true,
          items: systems.map((s) => DropdownMenuItem(value: s, child: Text(s.name.pick(locale)))).toList(),
          onChanged: (s) {
            if (s != null) onSelected(s);
          },
        ),
      ),
    );
  }
}
