import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/entities.dart';
import '../../../core/realtime/live_query.dart';
import '../data/discovery_providers.dart';
import '../domain/discovery_repository.dart';

class SearchFilter {
  const SearchFilter({this.query = '', this.category, this.sortByWait = false});

  final String query;
  final BusinessType? category;

  /// FR-28: shortest estimated wait first (closed / unknown last).
  final bool sortByWait;
}

final searchFilterProvider =
    NotifierProvider<SearchFilterController, SearchFilter>(SearchFilterController.new);

class SearchFilterController extends Notifier<SearchFilter> {
  @override
  SearchFilter build() => const SearchFilter();

  void setQuery(String q) => state = SearchFilter(query: q, category: state.category, sortByWait: state.sortByWait);

  void setCategory(BusinessType? c) =>
      state = SearchFilter(query: state.query, category: c, sortByWait: state.sortByWait);

  void toggleSortByWait() =>
      state = SearchFilter(query: state.query, category: state.category, sortByWait: !state.sortByWait);
}

/// TODO(FR-6): pass device location for distance sorting.
final searchResultsProvider = FutureProvider.autoDispose<List<BranchSummary>>((ref) async {
  final f = ref.watch(searchFilterProvider);
  final list = await ref.watch(discoveryRepositoryProvider).search(query: f.query, category: f.category);
  if (!f.sortByWait) return list;
  int key(BranchSummary s) => s.shortestWait?.maxMinutes ?? 1 << 30;
  return [...list]..sort((a, b) => key(a).compareTo(key(b)));
});

/// Branch page with live queue numbers.
final branchDetailsProvider = StreamProvider.autoDispose.family<BranchDetails, String>(
  (ref, branchId) =>
      liveQuery(ref, branchId, () => ref.read(discoveryRepositoryProvider).branchDetails(branchId)),
);
