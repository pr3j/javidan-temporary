import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../shared/models/supporter.dart';
import '../../shared/repositories/supporter_repository.dart';

/// State for the Supporters list: the currently loaded page(s), whether
/// more exist, whether a page is in flight, and the active search query.
class SupportersState {
  const SupportersState({
    this.items = const [],
    this.hasMore = true,
    this.isLoading = false,
    this.query = '',
  });

  final List<Supporter> items;
  final bool hasMore;
  final bool isLoading;
  final String query;

  SupportersState copyWith({List<Supporter>? items, bool? hasMore, bool? isLoading, String? query}) => SupportersState(
        items: items ?? this.items,
        hasMore: hasMore ?? this.hasMore,
        isLoading: isLoading ?? this.isLoading,
        query: query ?? this.query,
      );
}

/// Drives the "infinite pages" behavior the Supporters screen needs: it
/// loads a page at a time and appends to what's already shown, rather
/// than the repository or database ever handing back the whole list at
/// once. A new search query resets pagination and starts over.
class SupportersController extends StateNotifier<SupportersState> {
  SupportersController(this._repo) : super(const SupportersState()) {
    loadMore();
  }

  final SupporterRepository _repo;
  static const pageSize = 30;

  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore) return;
    state = state.copyWith(isLoading: true);

    final page = await _repo.page(
      offset: state.items.length,
      limit: pageSize,
      query: state.query.trim().isEmpty ? null : state.query.trim(),
    );

    state = state.copyWith(
      items: [...state.items, ...page],
      hasMore: page.length == pageSize,
      isLoading: false,
    );
  }

  Future<void> setQuery(String query) async {
    if (query == state.query) return;
    state = SupportersState(query: query);
    await loadMore();
  }
}

final supportersControllerProvider = StateNotifierProvider.autoDispose<SupportersController, SupportersState>(
  (ref) => SupportersController(ref.watch(supporterRepositoryProvider)),
);
