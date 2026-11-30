import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/tokens/app_breakpoints.dart';
import '../../core/design_system/tokens/app_spacing.dart';
import '../../core/localization/generated/app_localizations.dart';

/// §19: the broader cultural archive — an exploration space organized by
/// category. Categories are illustrative placeholders; the real set should
/// come from the content manifest once connected to a live archive, kept
/// data-driven and extensible rather than hardcoded long-term.
class ArchiveScreen extends StatelessWidget {
  const ArchiveScreen({super.key});

  static const _categoryIcons = <IconData>[
    Icons.people_alt_outlined,
    Icons.account_balance_outlined,
    Icons.menu_book_outlined,
    Icons.auto_awesome_outlined,
    Icons.translate_outlined,
    Icons.place_outlined,
    Icons.palette_outlined,
    Icons.music_note_outlined,
    Icons.celebration_outlined,
    Icons.event_outlined,
    Icons.nightlight_outlined,
    Icons.source_outlined,
  ];

  List<String> _categoryLabels(AppLocalizations l10n) => [
        l10n.archiveCategoryPeople,
        l10n.archiveCategoryHistory,
        l10n.archiveCategoryLiterature,
        l10n.archiveCategoryMythology,
        l10n.archiveCategoryLanguages,
        l10n.archiveCategoryPlaces,
        l10n.archiveCategoryArts,
        l10n.archiveCategoryMusic,
        l10n.archiveCategoryTraditions,
        l10n.archiveCategoryFestivals,
        l10n.archiveCategoryAstronomy,
        l10n.archiveCategorySources,
      ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final labels = _categoryLabels(l10n);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navArchive),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () => context.push('/more/search')),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(AppSpacing.lg),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: AppBreakpoints.columnsFor(context, minColumns: 2, maxColumns: 4, targetItemWidth: 220),
          mainAxisSpacing: AppSpacing.md,
          crossAxisSpacing: AppSpacing.md,
          childAspectRatio: 1.5,
        ),
        itemCount: _categoryIcons.length,
        itemBuilder: (context, index) {
          return Container(
            decoration: BoxDecoration(
              border: Border.all(color: theme.dividerColor),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(_categoryIcons[index], color: theme.colorScheme.secondary),
                const SizedBox(height: AppSpacing.xs),
                Text(labels[index], style: theme.textTheme.titleMedium),
              ],
            ),
          );
        },
      ),
    );
  }
}
