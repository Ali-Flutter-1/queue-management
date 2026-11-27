import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/entities.dart';
import '../../../core/realtime/live_query.dart';
import '../data/discovery_providers.dart';
import '../domain/discovery_repository.dart';

class SearchFilter {
  const SearchFilter({this.query = '', this.category});

  final String query;
  final BusinessType? category;
}

final searchFilterProvider =
    NotifierProvider<SearchFilterController, SearchFilter>(SearchFilterController.new);

class SearchFilterController extends Notifier<SearchFilter> {
  @override
  SearchFilter build() => const SearchFilter();

  void setQuery(String q) => state = SearchFilter(query: q, category: state.category);

  void setCategory(BusinessType? c) => state = SearchFilter(query: state.query, category: c);
}

/// TODO(FR-6): pass device location for distance sorting.
final searchResultsProvider = FutureProvider.autoDispose<List<BranchSummary>>((ref) {
  final f = ref.watch(searchFilterProvider);
  return ref.watch(discoveryRepositoryProvider).search(query: f.query, category: f.category);
});

/// Branch page with live queue numbers.
final branchDetailsProvider = StreamProvider.autoDispose.family<BranchDetails, String>(
  (ref, branchId) =>
      liveQuery(ref, branchId, () => ref.read(discoveryRepositoryProvider).branchDetails(branchId)),
);
