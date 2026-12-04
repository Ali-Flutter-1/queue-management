import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/entities.dart';
import 'package:queue/core/domain/geo.dart';
import 'package:queue/core/errors/app_failure.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';

Matcher _failsWith(AppErrorCode code) => throwsA(isA<AppFailure>().having((f) => f.code, 'code', code));

void main() {
  late FakeBackend backend;
  var n = 0;
  String key() => 'k${n++}';
  setUp(() => backend = FakeBackend(clock: () => DateTime(2026, 11, 25, 12)));
  tearDown(() => backend.dispose());

  test('isValidCoordinate', () {
    expect(isValidCoordinate(31.52, 74.35), isTrue);
    expect(isValidCoordinate(91, 74), isFalse);
    expect(isValidCoordinate(31, 181), isFalse);
    expect(isValidCoordinate(0, 0), isFalse, reason: 'a common "no fix" value');
    expect(isValidCoordinate(double.nan, 74), isFalse);
  });

  test('register with a pin; half or impossible pins are refused', () async {
    await backend.verifyOtp('03119999999', fakeOtpCode);
    expect(
        backend.registerBusiness(
            name: 'A', type: BusinessType.salon, branchName: 'B', address: 'C', lat: 31.5, idempotencyKey: key()),
        _failsWith(AppErrorCode.invalidInput));
    expect(
        backend.registerBusiness(
            name: 'A', type: BusinessType.salon, branchName: 'B', address: 'C', lat: 95, lng: 74, idempotencyKey: key()),
        _failsWith(AppErrorCode.invalidInput));
    await backend.registerBusiness(
        name: 'Glow', type: BusinessType.salon, branchName: 'DHA', address: 'Phase 5', lat: 31.47, lng: 74.41,
        idempotencyKey: key());
    final br = backend.branches.values.singleWhere((b) => b.name == 'DHA');
    expect((br.lat, br.lng), (31.47, 74.41));
  });

  test('saveBranchLocation: admins only; sets, moves and clears the pin', () async {
    const id = FakeBackend.demoBranchId;
    await backend.verifyOtp('03001234567', fakeOtpCode);
    expect(backend.saveBranchLocation(id, address: 'x', idempotencyKey: key()), _failsWith(AppErrorCode.forbidden));

    await backend.actAs(fakeStaffPhone, () async {
      expect(backend.saveBranchLocation(id, address: '  ', idempotencyKey: key()), _failsWith(AppErrorCode.invalidInput));
      final moved =
          await backend.saveBranchLocation(id, address: 'MM Alam Road', lat: 31.51, lng: 74.35, idempotencyKey: key());
      expect((moved.address, moved.lat, moved.lng), ('MM Alam Road', 31.51, 74.35));
      expect(moved.notifyChannel, NotifyChannel.whatsapp, reason: 'other settings kept');
      final cleared = await backend.saveBranchLocation(id, address: 'MM Alam Road', idempotencyKey: key());
      expect(cleared.lat, isNull);
    });
  });
}
