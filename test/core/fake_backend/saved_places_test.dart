import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/entities.dart';
import 'package:queue/core/domain/schedule.dart';
import 'package:queue/core/errors/app_failure.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';

void main() {
  var n = 0;
  String key() => 'k${n++}';

  test('saved places: own list, newest first, unsave, idempotent', () async {
    final backend = FakeBackend(clock: () => DateTime(2026, 11, 25, 12));
    addTearDown(backend.dispose);
    await backend.verifyOtp('03001111111', fakeOtpCode);

    expect(await backend.savedPlaces(), isEmpty);
    await backend.setSaved(FakeBackend.demoBranchId, true, idempotencyKey: key());
    await backend.setSaved(FakeBackend.clinicBranchId, true, idempotencyKey: key());
    // Saving again moves nothing around and adds no duplicate.
    final again = key();
    await backend.setSaved(FakeBackend.clinicBranchId, true, idempotencyKey: again);
    await backend.setSaved(FakeBackend.clinicBranchId, true, idempotencyKey: again);

    final saved = await backend.savedPlaces();
    expect(saved.map((s) => s.branch.id), [FakeBackend.clinicBranchId, FakeBackend.demoBranchId]);
    expect(saved.first.openState, isNotNull);
    expect(saved.first.openState!.status, OpenStatus.open);

    // Another customer sees only their own.
    await backend.actAs('03002222222', () async {
      expect(await backend.savedPlaces(), isEmpty);
    });

    await backend.setSaved(FakeBackend.demoBranchId, false, idempotencyKey: key());
    expect((await backend.savedPlaces()).map((s) => s.branch.id), [FakeBackend.clinicBranchId]);
  });

  test('saved places: unknown branch refused, suspended business drops out', () async {
    final backend = FakeBackend(clock: () => DateTime(2026, 11, 25, 12));
    addTearDown(backend.dispose);
    await backend.verifyOtp('03001111111', fakeOtpCode);

    await expectLater(
      backend.setSaved('no-such-branch', true, idempotencyKey: key()),
      throwsA(isA<AppFailure>().having((f) => f.code, 'code', AppErrorCode.notFound)),
    );

    await backend.setSaved(FakeBackend.demoBranchId, true, idempotencyKey: key());
    final businessId = backend.branches[FakeBackend.demoBranchId]!.businessId;
    await backend.actAs(fakeAdminPhone, () async {
      await backend.setBusinessStatus(businessId, BusinessStatus.suspended, idempotencyKey: key());
    });
    expect(await backend.savedPlaces(), isEmpty);
    // Unsaving still works while suspended.
    await backend.setSaved(FakeBackend.demoBranchId, false, idempotencyKey: key());
  });
}
