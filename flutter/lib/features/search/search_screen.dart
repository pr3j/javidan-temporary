import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/design_system/tokens/app_breakpoints.dart';
import '../../core/design_system/tokens/app_spacing.dart';
import '../../core/design_system/widgets/app_states.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../shared/models/person.dart';

/// §20, §44: fast local search. Currently searches people; the same
/// pattern (repository.search + a debounced query provider) extends
/// naturally to Shahnameh sections and festivals as those repositories
/// grow search methods — kept to one entity for now rather than faking
/// breadth. Results lay out as a grid on tablets and unfolded foldables
/// rather than stretching a phone list across the screen.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      setState(() => _query = value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final resultsAsync = _query.trim().isEmpty ? null : ref.watch(personSearchProvider(_query.trim()));

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          decoration: InputDecoration(hintText: l10n.searchHint, border: InputBorder.none),
          onChanged: _onChanged,
        ),
      ),
      body: resultsAsync == null
          ? const SizedBox.shrink()
          : resultsAsync.when(
              data: (results) => results.isEmpty
                  ? EmptyState(title: l10n.searchNoResults)
                  : AppBreakpoints.isWide(context)
                      ? _SearchResultGrid(results: results, locale: locale)
                      : _SearchResultList(results: results, locale: locale),
              loading: () => const LoadingState(),
              error: (error, stack) => ErrorState(title: l10n.errorGenericTitle),
            ),
    );
  }
}

class _SearchResultList extends StatelessWidget {
  const _SearchResultList({required this.results, required this.locale});
  final List<Person> results;
  final String locale;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final person = results[index];
        return ListTile(
          title: Text(person.name.pick(locale)),
          subtitle: person.shortDescription != null ? Text(person.shortDescription!.pick(locale)) : null,
          onTap: () => context.push('/memory/person/${person.id}'),
        );
      },
    );
  }
}

class _SearchResultGrid extends StatelessWidget {
  const _SearchResultGrid({required this.results, required this.locale});
  final List<Person> results;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.lg),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: AppBreakpoints.columnsFor(context, minColumns: 2, maxColumns: 4, targetItemWidth: 280),
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        childAspectRatio: 2.6,
      ),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final person = results[index];
        return InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          onTap: () => context.push('/memory/person/${person.id}'),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              border: Border.all(color: theme.dividerColor),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(person.name.pick(locale), maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleMedium),
                if (person.shortDescription != null)
                  Text(
                    person.shortDescription!.pick(locale),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
