import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/tokens/app_spacing.dart';
import '../../core/design_system/widgets/app_states.dart';
import '../../core/localization/generated/app_localizations.dart';
import 'supporters_controller.dart';

/// Everyone who has supported the project, listed with no distinction
/// between how much anyone gave. Search finds a specific name; scrolling
/// near the end of the list loads the next page automatically rather
/// than requiring a "load more" tap or fetching everything up front —
/// this is expected to grow into a long list over time.
///
/// This screen is manually curated: there is no automated payment-webhook
/// pipeline behind it. Records arrive the same way all other content
/// does, through the sync engine's `supporters` dataset (see
/// SyncService), added by the project's maintainer.
class SupportersScreen extends ConsumerStatefulWidget {
  const SupportersScreen({super.key});

  @override
  ConsumerState<SupportersScreen> createState() => _SupportersScreenState();
}

class _SupportersScreenState extends ConsumerState<SupportersScreen> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels < _scrollController.position.maxScrollExtent - 300) return;
    ref.read(supportersControllerProvider.notifier).loadMore();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      ref.read(supportersControllerProvider.notifier).setQuery(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(supportersControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.supportersTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.supportersIntro,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: l10n.supportersSearchHint,
                    prefixIcon: const Icon(Icons.search, size: 20),
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: _onSearchChanged,
                ),
              ],
            ),
          ),
          Expanded(
            child: state.items.isEmpty && !state.isLoading
                ? EmptyState(title: l10n.supportersEmptyTitle, message: l10n.supportersEmptyMessage)
                : ListView.separated(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    itemCount: state.items.length + (state.hasMore ? 1 : 0),
                    separatorBuilder: (context, index) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      if (index >= state.items.length) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                          child: LoadingState(),
                        );
                      }
                      final supporter = state.items[index];
                      // Every entry renders with identical styling and
                      // weight, regardless of position in the list — see
                      // the module comment on Supporter for why there is
                      // no amount to display in the first place.
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                        leading: const CircleAvatar(child: Icon(Icons.favorite_border, size: 18)),
                        title: Text(supporter.name),
                        subtitle: supporter.note != null ? Text(supporter.note!) : null,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
