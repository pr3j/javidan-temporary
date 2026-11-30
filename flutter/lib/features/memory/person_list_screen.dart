import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/design_system/tokens/app_breakpoints.dart';
import '../../core/design_system/tokens/app_spacing.dart';
import '../../core/design_system/widgets/app_states.dart';
import '../../core/design_system/widgets/evidence_badge.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../shared/models/person.dart';
import 'person_detail_screen.dart';

/// §19, §44: "Memory" — the archive of people. An exploration space, not a
/// database admin panel.
///
/// On a phone, this is a plain list that pushes into the detail route on
/// tap. On a tablet or unfolded foldable, it becomes a master-detail
/// split: the list stays on the left, and selecting a person shows their
/// profile inline on the right, using the same [PersonDetailScreen]
/// embedded directly rather than pushed as a new route.
///
/// Deliberate simplification: selection in wide mode does not change the
/// URL and does not create a back-stack entry — switching between two
/// people on a tablet does not need "back" to make sense of, and this
/// avoids restructuring GoRouter's per-branch navigator just for this.
/// Deep links to a specific person (`/memory/person/:id`) still work
/// exactly as before on any screen size; they simply push, as they
/// always did, rather than opening pre-selected inside the split view.
class PersonListScreen extends ConsumerStatefulWidget {
  const PersonListScreen({super.key});

  @override
  ConsumerState<PersonListScreen> createState() => _PersonListScreenState();
}

class _PersonListScreenState extends ConsumerState<PersonListScreen> {
  String? _selectedPersonId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final people = ref.watch(peopleListProvider);
    final isWide = AppBreakpoints.isWide(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navMemory)),
      body: people.when(
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(title: l10n.errorContentUnavailableTitle, message: l10n.errorContentUnavailableMessage);
          }

          if (!isWide) {
            return _PersonList(people: list, onSelect: (id) => context.push('/memory/person/$id'));
          }

          return Row(
            children: [
              SizedBox(
                width: 360,
                child: _PersonList(
                  people: list,
                  selectedId: _selectedPersonId,
                  onSelect: (id) => setState(() => _selectedPersonId = id),
                ),
              ),
              const VerticalDivider(width: 1),
              Expanded(
                child: _selectedPersonId == null
                    ? EmptyState(title: l10n.masterDetailSelectTitle, message: l10n.masterDetailSelectPersonMessage)
                    : PersonDetailScreen(key: ValueKey(_selectedPersonId), personId: _selectedPersonId!),
              ),
            ],
          );
        },
        loading: () => const LoadingState(),
        error: (error, stack) => ErrorState(title: l10n.errorGenericTitle, onRetry: () => ref.invalidate(peopleListProvider)),
      ),
    );
  }
}

class _PersonList extends StatelessWidget {
  const _PersonList({required this.people, required this.onSelect, this.selectedId});
  final List<Person> people;
  final ValueChanged<String> onSelect;
  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      itemCount: people.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final person = people[index];
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
          leading: _Portrait(person: person, size: 44),
          title: Text(person.name.pick(locale)),
          subtitle: person.yearDisplay != null ? Text(person.yearDisplay!.pick(locale)) : null,
          trailing: EvidenceBadge(status: person.evidenceStatus, dense: true),
          selected: person.id == selectedId,
          selectedTileColor: theme.colorScheme.secondary.withValues(alpha: 0.08),
          onTap: () => onSelect(person.id),
        );
      },
    );
  }
}

class _Portrait extends StatelessWidget {
  const _Portrait({required this.person, required this.size});
  final Person person;
  final double size;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheSize = (size * dpr).round();
    final imageUrl = person.thumbnailUrl ?? person.portraitUrl;
    return Semantics(
      image: true,
      label: person.name.pick(locale),
      child: ClipOval(
        child: SizedBox(
          width: size,
          height: size,
          child: imageUrl != null
              ? CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.cover,
                  memCacheWidth: cacheSize,
                  memCacheHeight: cacheSize,
                )
              : Container(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: const Icon(Icons.person_outline),
                ),
        ),
      ),
    );
  }
}
