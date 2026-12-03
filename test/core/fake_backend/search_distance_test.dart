import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';
import 'package:queue/features/discovery/presentation/discovery_providers.dart';

void main() {
  late FakeBackend backend;
  setUp(() => backend = FakeBackend(clock: () => DateTime(2026, 11, 25, 12)));
  tearDown(() => backend.dispose());

  test('search returns distance only when a location is sent; nearest sorts by it', () async {
    final none = await backend.search();
    expect(none.every((s) => s.distanceKm == null), isTrue);

    // Standing near the hospital (Canal Road).
    final near = await backend.search(lat: 31.47, lng: 74.27);
    expect(near.every((s) => s.distanceKm != null), isTrue);
    final ordered = sortResults(near, SearchSort.nearest).map((s) => s.branch.id).toList();
    expect(ordered, [FakeBackend.hospitalBranchId, FakeBackend.clinicBranchId, FakeBackend.demoBranchId]);
  });
}
