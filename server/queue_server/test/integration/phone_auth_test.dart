import 'package:queue_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('phone sign-in', (sb, endpoints) {
    setUpAll(initAuth);

    test('bad numbers are refused', () async {
      await expectLater(endpoints.phoneAuth.requestCode(sb, '12345'), failsWith('INVALID_INPUT'));
    });

    test('wrong code fails; dev code signs in and reuses the same person', () async {
      await endpoints.phoneAuth.requestCode(sb, '+92 300 1112223');
      await expectLater(endpoints.phoneAuth.verifyCode(sb, '03001112223', '000000'), failsWith('INVALID_OTP'));
      final first = await endpoints.phoneAuth.verifyCode(sb, '0300 1112223', '123456');
      expect(first.token, isNotEmpty);
      // The challenge is used up.
      await expectLater(endpoints.phoneAuth.verifyCode(sb, '03001112223', '123456'), failsWith('INVALID_OTP'));
      await endpoints.phoneAuth.requestCode(sb, '03001112223');
      final second = await endpoints.phoneAuth.verifyCode(sb, '03001112223', '123456');
      expect(second.authUserId, first.authUserId);
      expect(await AppUser.db.count(sb.build(), where: (t) => t.phone.equals('03001112223')), 1);
    });

    test('too many wrong tries lock the code; too many requests are rate limited', () async {
      await endpoints.phoneAuth.requestCode(sb, '03004445556');
      for (var i = 0; i < 5; i++) {
        await expectLater(endpoints.phoneAuth.verifyCode(sb, '03004445556', '999999'), failsWith('INVALID_OTP'));
      }
      await expectLater(endpoints.phoneAuth.verifyCode(sb, '03004445556', '123456'), failsWith('INVALID_OTP'));
      await endpoints.phoneAuth.requestCode(sb, '03004445556');
      await endpoints.phoneAuth.requestCode(sb, '03004445556');
      await expectLater(endpoints.phoneAuth.requestCode(sb, '03004445556'), failsWith('RATE_LIMITED'));
    });

    test('only a hash of the code is stored', () async {
      await endpoints.phoneAuth.requestCode(sb, '03007778889');
      final row = (await OtpChallenge.db.findFirstRow(sb.build(), where: (t) => t.phone.equals('03007778889')))!;
      expect(row.codeHash, isNot(contains('123456')));
      expect(row.codeHash.length, 64);
    });
  });
}
