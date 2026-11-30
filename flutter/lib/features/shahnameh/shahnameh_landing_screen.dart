import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/design_system/tokens/app_breakpoints.dart';
import '../../core/design_system/tokens/app_spacing.dart';
import '../../core/design_system/widgets/app_states.dart';
import '../../core/design_system/widgets/manuscript_ornament.dart';
import '../../core/design_system/widgets/section_header.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../shared/models/shahnameh_section.dart';

/// §12-14, §44: the Shahnameh landing page — today's reading up top, a
/// quiet literary progress indicator, then the full chapter list beneath,
/// laid out as a grid on tablets and unfolded foldables rather than one
/// very wide, sparse column.
class ShahnamehLandingScreen extends ConsumerWidget {
  const ShahnamehLandingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final sectionsAsync = ref.watch(shahnamehSectionsProvider);
    final completedAsync = ref.watch(completedSectionIdsProvider);
    final nextUpAsync = ref.watch(nextShahnamehSectionProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.shahnamehLandingTitle)),
      body: sectionsAsync.when(
        data: (sections) {
          if (sections.isEmpty) {
            return EmptyState(title: l10n.errorContentUnavailableTitle, message: l10n.errorContentUnavailableMessage);
          }
          final completed = completedAsync.valueOrNull ?? <String>{};
          final isWide = AppBreakpoints.isWide(context);

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const IlluminatedCorner(),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        l10n.shahnamehProgress(completed.length, sections.length),
                        style: theme.textTheme.displayMedium,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: sections.isEmpty ? 0 : completed.length / sections.length,
                          minHeight: 3,
                          backgroundColor: theme.colorScheme.outline.withValues(alpha: 0.15),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      nextUpAsync.when(
                        data: (next) => FilledButton.icon(
                          onPressed: next == null ? null : () => context.push('/shahnameh/reader/${next.id}'),
                          icon: const Icon(Icons.auto_stories_outlined, size: 18),
                          label: Text(next == null ? l10n.shahnamehCaughtUp : l10n.homeContinueShahnameh),
                        ),
                        loading: () => const LoadingState(),
                        error: (e, s) => const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
              SliverToBoxAdapter(child: SectionHeader(title: l10n.shahnamehLandingTitle)),
              if (isWide)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: AppBreakpoints.columnsFor(context, minColumns: 2, maxColumns: 3, targetItemWidth: 340),
                      mainAxisSpacing: AppSpacing.sm,
                      crossAxisSpacing: AppSpacing.md,
                      childAspectRatio: 3.6,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _ChapterTile(
                        section: sections[index],
                        isDone: completed.contains(sections[index].id),
                        locale: locale,
                        bordered: true,
                      ),
                      childCount: sections.length,
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _ChapterTile(
                      section: sections[index],
                      isDone: completed.contains(sections[index].id),
                      locale: locale,
                      bordered: false,
                    ),
                    childCount: sections.length,
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
            ],
          );
        },
        loading: () => const LoadingState(),
        error: (error, stack) => ErrorState(title: l10n.errorGenericTitle, onRetry: () => ref.invalidate(shahnamehSectionsProvider)),
      ),
    );
  }
}

class _ChapterTile extends StatelessWidget {
  const _ChapterTile({required this.section, required this.isDone, required this.locale, required this.bordered});
  final ShahnamehSection section;
  final bool isDone;
  final String locale;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final icon = Icon(
      isDone ? Icons.check_circle_outline : Icons.circle_outlined,
      size: 20,
      color: isDone ? theme.colorScheme.secondary : theme.colorScheme.outline,
    );

    final tile = ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: bordered ? AppSpacing.sm : AppSpacing.lg),
      leading: icon,
      title: Text(section.title.pick(locale), maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: section.chapter != null ? Text(section.chapter!.pick(locale), maxLines: 1, overflow: TextOverflow.ellipsis) : null,
      trailing: Text(l10n.homeShahnamehMinutes(section.estimatedMinutes), style: theme.textTheme.labelSmall),
      onTap: () => context.push('/shahnameh/reader/${section.id}'),
    );

    if (!bordered) return tile;

    return Container(
      decoration: BoxDecoration(border: Border.all(color: theme.dividerColor), borderRadius: BorderRadius.circular(AppSpacing.radiusMd)),
      child: tile,
    );
  }
}
