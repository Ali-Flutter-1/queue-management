import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/entities.dart';
import 'package:queue/core/domain/queue_rules.dart';
import 'package:queue/core/domain/ticket_status.dart';
import 'package:queue/core/errors/app_failure.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';

const _branch = FakeBackend.demoBranchId;

Matcher _failsWith(AppErrorCode code) =>
    throwsA(isA<AppFailure>().having((f) => f.code, 'code', code));

void main() {
  late FakeBackend backend;
  var n = 0;
  String key() => 'k${n++}';

  setUp(() => backend = FakeBackend(clock: () => DateTime(2026, 11, 25, 12)));
  tearDown(() => backend.dispose());

  group('slugs (domain)', () {
    test('slugify and validation', () {
      expect(slugify('Fade Barbers & Co.'), 'fade-barbers-co');
      expect(slugify('  Ali\'s   Salon '), 'ali-s-salon');
      expect(slugify('AB'), startsWith('business-'));
      expect(isValidSlug('fade-barbers'), isTrue);
      expect(isValidSlug('Fade'), isFalse);
      expect(isValidSlug('-fade'), isFalse);
      expect(isValidSlug('fa--de'), isFalse);
      expect(isValidSlug('ab'), isFalse);
    });
  });

  group('public page (FR-26)', () {
    test('works signed out; unknown or pending businesses are not found', () async {
      final page = await backend.businessPage('fade-barbers');
      expect(page.business.name, 'Fade Barbers');
      expect(page.services, isNotEmpty);
      expect(backend.businessPage('nope'), _failsWith(AppErrorCode.notFound));

      await backend.verifyOtp('03001111111', fakeOtpCode);
      final biz = await backend.registerBusiness(
          name: 'Fade Barbers', type: BusinessType.barber, branchName: 'DHA', address: 'x', idempotencyKey: key());
      expect(biz.slug, 'fade-barbers-2', reason: 'unique slug from the name');
      expect(backend.businessPage(biz.slug), _failsWith(AppErrorCode.notFound), reason: 'pending');
    });

    test('admin changes link name and hides from search; link still works (FR-35)', () async {
      await backend.verifyOtp(fakeStaffPhone, fakeOtpCode);
      expect(
        backend.savePublicProfile(FakeBackend.demoBusinessId, slug: 'city-clinic', listedInDiscovery: true, idempotencyKey: key()),
        _failsWith(AppErrorCode.slugTaken),
      );
      expect(
        backend.savePublicProfile(FakeBackend.demoBusinessId, slug: 'Bad Slug', listedInDiscovery: true, idempotencyKey: key()),
        _failsWith(AppErrorCode.invalidInput),
      );
      await backend.savePublicProfile(FakeBackend.demoBusinessId,
          slug: 'fade-gulberg', listedInDiscovery: false, idempotencyKey: key());

      expect((await backend.search()).map((r) => r.business.name), isNot(contains('Fade Barbers')));
      expect((await backend.businessPage('fade-gulberg')).business.name, 'Fade Barbers');
      expect(backend.businessPage('fade-barbers'), _failsWith(AppErrorCode.notFound));
    });

    test('only admins of that business can change it', () async {
      await backend.verifyOtp(fakeClinicStaffPhone, fakeOtpCode);
      expect(
        backend.savePublicProfile(FakeBackend.demoBusinessId, slug: 'x-y-z', listedInDiscovery: true, idempotencyKey: key()),
        _failsWith(AppErrorCode.forbidden),
      );
    });
  });

  group('guest web ticket (FR-25)', () {
    test('join without an account, follow position with the secret link', () async {
      final g = await backend.joinAsGuest(
          branchId: _branch, serviceId: 'svc-haircut', name: 'Usman', idempotencyKey: key());
      expect(g.ticket.source, TicketSource.web);
      expect(g.ticket.tokenNo, 3);
      final pos = await backend.guestPosition(g.ticket.id, g.accessToken);
      expect(pos.peopleAhead, 2);

      expect(backend.guestPosition(g.ticket.id, 'wrong'), _failsWith(AppErrorCode.forbidden));

      // Staff see it like any other ticket, with its name.
      final board = await backend.actAs(fakeStaffPhone, () => backend.board(_branch));
      expect(board.map((e) => e.displayName), contains('Usman'));
    });

    test('same idempotency key → same ticket and link', () async {
      final a = await backend.joinAsGuest(branchId: _branch, serviceId: 'svc-haircut', name: 'A', idempotencyKey: 'same');
      final b = await backend.joinAsGuest(branchId: _branch, serviceId: 'svc-haircut', name: 'A', idempotencyKey: 'same');
      expect(b.ticket.id, a.ticket.id);
      expect(b.accessToken, a.accessToken);
    });

    test('phone limits: one active ticket and the no-show block apply per phone', () async {
      await backend.joinAsGuest(
          branchId: _branch, serviceId: 'svc-haircut', name: 'A', phone: '0300 1234567', idempotencyKey: key());
      expect(
        backend.joinAsGuest(
            branchId: _branch, serviceId: 'svc-beard', name: 'A again', phone: '03001234567', idempotencyKey: key()),
        _failsWith(AppErrorCode.alreadyHasActiveTicket),
      );
      expect(
        backend.joinAsGuest(branchId: _branch, serviceId: 'svc-haircut', name: 'X', phone: '12', idempotencyKey: key()),
        _failsWith(AppErrorCode.invalidInput),
      );
      // Without a phone there is nothing to limit on.
      await backend.joinAsGuest(branchId: _branch, serviceId: 'svc-haircut', name: 'B', idempotencyKey: key());
    });

    test('repeat no-shows by phone block web joining', () async {
      for (var i = 0; i < noShowLimit; i++) {
        final g = await backend.joinAsGuest(
            branchId: _branch, serviceId: 'svc-beard', name: 'Late', phone: '03009999999', idempotencyKey: key());
        await backend.actAs(fakeStaffPhone, () async {
          await backend.act(g.ticket.id, TicketAction.noShow, idempotencyKey: key());
        });
      }
      expect(
        backend.joinAsGuest(
            branchId: _branch, serviceId: 'svc-beard', name: 'Late', phone: '03009999999', idempotencyKey: key()),
        _failsWith(AppErrorCode.tooManyNoShows),
      );
    });

    test('guest can leave and check in with the link', () async {
      await backend.actAs(fakeStaffPhone, () => backend.saveBranchSettings(_branch,
          requireCheckIn: true, noShowMinutes: 10, idempotencyKey: key()));
      final g = await backend.joinAsGuest(branchId: _branch, serviceId: 'svc-haircut', name: 'C', idempotencyKey: key());
      expect((await backend.guestPosition(g.ticket.id, g.accessToken)).requiresCheckIn, isTrue);
      await backend.guestCheckIn(g.ticket.id, g.accessToken, backend.checkInCodeFor(_branch), idempotencyKey: key());
      expect((await backend.guestPosition(g.ticket.id, g.accessToken)).requiresCheckIn, isFalse);

      final cancelled = await backend.guestCancel(g.ticket.id, g.accessToken, idempotencyKey: key());
      expect(cancelled.status, TicketStatus.cancelled);
      expect(backend.guestCancel(g.ticket.id, 'nope', idempotencyKey: key()), _failsWith(AppErrorCode.forbidden));
    });

    test('closed branch refuses web joins', () async {
      backend.dispose();
      backend = FakeBackend(clock: () => DateTime(2026, 11, 29, 12)); // Sunday
      await backend.verifyOtp('03001111111', fakeOtpCode);
      final biz = await backend.registerBusiness(
          name: 'Sunday Bank', type: BusinessType.bank, branchName: 'Mall', address: 'x', idempotencyKey: key());
      final br = (await backend.branchesOf(biz.id)).single;
      final svc = await backend.saveService(branchId: br.id, name: 'Deposit', avgMinutes: 5, idempotencyKey: key());
      await backend.actAs(fakeAdminPhone,
          () => backend.setBusinessStatus(biz.id, BusinessStatus.approved, idempotencyKey: key()));
      expect(
        backend.joinAsGuest(branchId: br.id, serviceId: svc.id, name: 'Z', idempotencyKey: key()),
        _failsWith(AppErrorCode.branchClosed),
      );
    });

    test('reports count web guests as online joins, not walk-ins', () async {
      await backend.joinAsGuest(branchId: _branch, serviceId: 'svc-haircut', name: 'W', idempotencyKey: key());
      final r = await backend.actAs(fakeStaffPhone,
          () => backend.branchReport(_branch, from: DateTime(2026, 11, 25), to: DateTime(2026, 11, 25)));
      expect((r.walkIns, r.remoteJoins), (2, 1));
    });
  });
}
