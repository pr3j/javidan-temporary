import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/design_system/tokens/app_spacing.dart';
import '../../core/design_system/widgets/app_states.dart';
import '../../core/design_system/widgets/evidence_badge.dart';
import '../../core/design_system/widgets/manuscript_ornament.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../shared/models/person.dart';

/// §10-11: the person / memory page. Fields render only when present —
/// this must never assume every record is equally complete.
class PersonDetailScreen extends ConsumerWidget {
  const PersonDetailScreen({super.key, required this.personId});
  final String personId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final personAsync = ref.watch(personByIdProvider(personId));

    return Scaffold(
      body: personAsync.when(
        data: (person) => person == null
            ? Center(child: EmptyState(title: l10n.errorContentUnavailableTitle))
            : _PersonDetailBody(person: person),
        loading: () => const LoadingState(),
        error: (error, stack) => ErrorState(title: l10n.errorGenericTitle, onRetry: () => ref.invalidate(personByIdProvider(personId))),
      ),
    );
  }
}

class _PersonDetailBody extends ConsumerWidget {
  const _PersonDetailBody({required this.person});
  final Person person;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 220,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            background: Semantics(
              image: true,
              label: person.name.pick(locale),
              child: person.portraitUrl != null
                  ? CachedNetworkImage(
                      imageUrl: person.portraitUrl!,
                      fit: BoxFit.cover,
                      memCacheHeight: (220 * MediaQuery.devicePixelRatioOf(context)).round(),
                    )
                  : Container(color: theme.colorScheme.surfaceContainerHighest),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xxl),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text(person.name.pick(locale), style: theme.textTheme.headlineMedium),
              if (person.yearDisplay != null)
                Text(person.yearDisplay!.pick(locale), style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline)),
              const SizedBox(height: AppSpacing.sm),
              EvidenceBadge(status: person.evidenceStatus),
              if (person.shortDescription != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(person.shortDescription!.pick(locale), style: theme.textTheme.bodyLarge),
              ],
              if (person.biography != null) ...[
                const SizedBox(height: AppSpacing.xl),
                const ManuscriptDivider(withMark: true),
                const SizedBox(height: AppSpacing.md),
                Text(l10n.personBiographyTitle, style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.sm),
                Text(person.biography!.pick(locale), style: theme.textTheme.bodyLarge),
              ],
              if (person.legacy.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xl),
                const ManuscriptDivider(withMark: true),
                const SizedBox(height: AppSpacing.md),
                Text(l10n.personLegacyTitle, style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.sm),
                ...person.legacy.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.title, style: theme.textTheme.titleMedium),
                        if (item.caption != null) Text(item.caption!, style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ),
              ],
              if (person.about != null) ...[
                const SizedBox(height: AppSpacing.xl),
                const ManuscriptDivider(withMark: true),
                const SizedBox(height: AppSpacing.md),
                Text(l10n.personAboutTitle, style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.sm),
                Text(person.about!.pick(locale), style: theme.textTheme.bodyLarge),
              ],
              if (person.sourceIds.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xl),
                const ManuscriptDivider(withMark: true),
                const SizedBox(height: AppSpacing.md),
                Text(l10n.personSourcesTitle, style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: person.sourceIds
                      .map((id) => ActionChip(label: Text(id), onPressed: () => context.push('/more/source/$id')))
                      .toList(),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              OutlinedButton.icon(
                onPressed: () => context.push(
                  '/more/contribute?category=person&topic=${Uri.encodeComponent(person.name.pick(locale))}',
                ),
                icon: const Icon(Icons.edit_note_outlined, size: 16),
                label: Text(l10n.contributeSuggestFromPerson),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}
