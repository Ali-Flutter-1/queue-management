import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/entities.dart';
import '../../../core/domain/geo.dart';
import '../../../core/realtime/live_query.dart';
import '../../auth/presentation/session_controller.dart';
import '../data/discovery_providers.dart';
import '../domain/discovery_repository.dart';

/// FR-28: how results are ordered. Default: as the server returns them.
enum SearchSort { none, shortestWait, nearest }

class SearchFilter {
  const SearchFilter({this.query = '', this.category, this.sort = SearchSort.none, this.origin});

  final String query;
  final BusinessType? category;
  final SearchSort sort;

  /// Device location, set only while sorting by distance (never stored).
  final GeoPoint? origin;

  bool get sortByWait => sort == SearchSort.shortestWait;
  bool get sortByDistance => sort == SearchSort.nearest;

  SearchFilter copyWith({String? query, BusinessType? Function()? category, SearchSort? sort, GeoPoint? Function()? origin}) =>
      SearchFilter(
        query: query ?? this.query,
        category: category == null ? this.category : category(),
        sort: sort ?? this.sort,
        origin: origin == null ? this.origin : origin(),
      );
}

final searchFilterProvider =
    NotifierProvider<SearchFilterController, SearchFilter>(SearchFilterController.new);

class SearchFilterController extends Notifier<SearchFilter> {
  @override
  SearchFilter build() => const SearchFilter();

  void setQuery(String q) => state = state.copyWith(query: q);

  void setCategory(BusinessType? c) => state = state.copyWith(category: () => c);

  void toggleSortByWait() =>
      state = state.copyWith(sort: state.sortByWait ? SearchSort.none : SearchSort.shortestWait, origin: () => null);

  /// Turns "nearest first" on with [origin], or off with null.
  void sortByDistance(GeoPoint? origin) =>
      state = state.copyWith(sort: origin == null ? SearchSort.none : SearchSort.nearest, origin: () => origin);
}

/// Ordering search results for display (not queue order, ADR-007): unknown
/// waits / distances go last.
List<BranchSummary> sortResults(List<BranchSummary> list, SearchSort sort) {
  num key(BranchSummary s) => switch (sort) {
        SearchSort.shortestWait => s.shortestWait?.maxMinutes ?? double.infinity,
        SearchSort.nearest => s.distanceKm ?? double.infinity,
        SearchSort.none => 0,
      };
  if (sort == SearchSort.none) return list;
  return [...list]..sort((a, b) => key(a).compareTo(key(b)));
}

final searchResultsProvider = FutureProvider.autoDispose<List<BranchSummary>>((ref) async {
  final f = ref.watch(searchFilterProvider);
  final list = await ref
      .watch(discoveryRepositoryProvider)
      .search(query: f.query, category: f.category, lat: f.origin?.lat, lng: f.origin?.lng);
  return sortResults(list, f.sort);
});

/// Branch page with live queue numbers.
final branchDetailsProvider = StreamProvider.autoDispose.family<BranchDetails, String>(
  (ref, branchId) =>
      liveQuery(ref, branchId, () => ref.read(discoveryRepositoryProvider).branchDetails(branchId)),
);

/// FR-33: my saved places, with distance when "Nearest" already has a
/// location (never asks for one by itself).
final savedPlacesProvider = FutureProvider.autoDispose<List<BranchSummary>>((ref) {
  ref.watch(sessionControllerProvider);
  final origin = ref.watch(searchFilterProvider.select((f) => f.origin));
  return ref.watch(discoveryRepositoryProvider).savedPlaces(lat: origin?.lat, lng: origin?.lng);
});

final savedBranchIdsProvider = Provider.autoDispose<Set<String>>(
  (ref) => {for (final s in ref.watch(savedPlacesProvider).value ?? const <BranchSummary>[]) s.branch.id},
);
