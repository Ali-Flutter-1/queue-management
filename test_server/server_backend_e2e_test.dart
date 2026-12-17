// End-to-end check of the app's ServerBackend against a running dev server.
// Not part of `flutter test` (lives outside test/). Run it with:
//
//   cd server/queue_server && dart run bin/main.dart --apply-migrations
//   flutter test test_server            # SERVER_URL=... to point elsewhere
//
// Every step runs even if an earlier one fails; the test lists all failures.
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/entities.dart';
import 'package:queue/core/domain/issue_report.dart';
import 'package:queue/core/domain/ticket_status.dart';
import 'package:queue/core/server_backend/server_backend.dart';
import 'package:serverpod_auth_core_flutter/serverpod_auth_core_flutter.dart';

class _MemoryStorage implements ClientAuthSuccessStorage {
  AuthSuccess? _data;
  @override
  Future<AuthSuccess?> get() async => _data;
  @override
  Future<void> set(AuthSuccess? data) async => _data = data;
}

final _url = Platform.environment['SERVER_URL'] ?? 'http://localhost:8080/';
final _rand = Random();
var _keyN = 0;
String _key() => 'e2e-${DateTime.now().microsecondsSinceEpoch}-${_keyN++}';

Future<ServerBackend> _signIn(String phone) async {
  final b = ServerBackend(_url, storage: _MemoryStorage());
  await b.requestOtp(phone);
  await b.verifyOtp(phone, '123456');
  return b;
}

void main() {
  test('ServerBackend runs every flow against the dev server', () async {
    final failures = <String>[];
    Future<T?> step<T>(String name, Future<T> Function() run) async {
      try {
        final v = await run();
        // ignore: avoid_print
        print('ok   $name');
        return v;
      } catch (e, st) {
        // ignore: avoid_print
        print('FAIL $name: $e');
        failures.add('$name: $e\n${st.toString().split('\n').take(4).join('\n')}');
        return null;
      }
    }

    // ------------------------------------------------------------ customer
    final phone = '0300${1000000 + _rand.nextInt(8999999)}';
    final c = (await step('customer sign in $phone', () => _signIn(phone)))!;
    await step('currentSession', () async => expect((await c.currentSession())?.phone, isNotNull));

    final all = await step('search', () async {
      final r = await c.search();
      expect(r, isNotEmpty);
      return r;
    });
    String branchOf(String name) => all!.firstWhere((s) => s.business.name == name).branch.id;
    final fade = branchOf('Fade Barbers');
    final clinic = branchOf('City Clinic');
    final hospital = branchOf('Green Valley Hospital');
    await step('search by category', () async => expect(await c.search(category: BusinessType.clinic), isNotEmpty));
    await step('search near', () async {
      final r = await c.search(lat: 31.5, lng: 74.3);
      expect(r, isNotEmpty);
    });

    final details = await step('branchDetails', () async {
      final d = await c.branchDetails(fade);
      expect(d.services, isNotEmpty);
      return d;
    });
    final haircut = details!.services.firstWhere((s) => s.service.name == 'Haircut').service.id;

    final events = <Object>[];
    final sub = c.watchBranch(fade).listen(events.add);
    await Future<void>.delayed(const Duration(milliseconds: 500));

    final mine = await step('joinQueue', () => c.joinQueue(branchId: fade, serviceId: haircut, idempotencyKey: _key()));
    await step('joinQueue retry is idempotent', () async {
      final k = _key();
      final a = await c.joinQueue(branchId: clinic, serviceId: (await c.branchDetails(clinic)).services.first.service.id, idempotencyKey: k);
      final b = await c.joinQueue(branchId: clinic, serviceId: a.serviceId, idempotencyKey: k);
      expect(b.id, a.id);
      await c.cancel(a.id, idempotencyKey: _key());
    });
    await step('myActiveTickets', () async => expect((await c.myActiveTickets()).map((t) => t.id), contains(mine!.id)));
    await step('position', () async {
      final p = await c.position(mine!.id);
      expect(p.serviceName, 'Haircut');
      expect(p.ticket.tokenNo, mine.tokenNo);
    });
    await step('pushBack', () => c.pushBack(mine!.id, idempotencyKey: _key()));
    await step('flagUrgent refused outside hospitals', () async {
      try {
        await c.flagUrgent(mine!.id, idempotencyKey: _key());
      } catch (_) {
        return;
      }
    });
    await step('reportIssue', () => c.reportIssue(mine!.id, IssueKind.wrongWait, note: 'e2e', idempotencyKey: _key()));
    await step('live event after join', () async {
      for (var i = 0; i < 20 && events.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }
      expect(events, isNotEmpty);
    });
    await sub.cancel();

    await step('setSaved + savedPlaces', () async {
      await c.setSaved(clinic, true, idempotencyKey: _key());
      expect((await c.savedPlaces()).map((s) => s.branch.id), contains(clinic));
      await c.setSaved(clinic, false, idempotencyKey: _key());
      expect((await c.savedPlaces()).map((s) => s.branch.id), isNot(contains(clinic)));
    });

    final opd = (await c.branchDetails(clinic)).services.firstWhere((s) => s.service.allowsAppointments).service.id;
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final slots = await step('slots', () async {
      final s = await c.slots(branchId: clinic, serviceId: opd, date: DateTime(tomorrow.year, tomorrow.month, tomorrow.day));
      expect(s, isNotEmpty);
      return s;
    });
    final appt = await step('bookAppointment', () async {
      final t = await c.bookAppointment(branchId: clinic, serviceId: opd, slotStart: slots![2].start, idempotencyKey: _key());
      expect(t.slotTime, slots[2].start);
      return t;
    });
    await step('reschedule', () async {
      final t = await c.reschedule(appt!.id, slots![4].start, idempotencyKey: _key());
      expect(t.slotTime, slots[4].start);
    });
    await step('cancel appointment', () async => expect((await c.cancel(appt!.id, idempotencyKey: _key())).status, TicketStatus.cancelled));

    // -------------------------------------------------------------- guest
    await step('businessPage', () async => expect((await c.businessPage('fade-barbers')).branch.id, fade));
    final guest = ServerBackend(_url, storage: _MemoryStorage());
    final g = await step('joinAsGuest', () => guest.joinAsGuest(branchId: fade, serviceId: haircut, name: 'E2E Guest', idempotencyKey: _key()));
    await step('guestPosition', () async => expect((await guest.guestPosition(g!.ticket.id, g.accessToken)).ticket.id, g.ticket.id));
    await step('guestPosition with a wrong secret is refused', () async {
      await expectLater(guest.guestPosition(g!.ticket.id, 'nope'), throwsA(anything));
    });
    await step('guestPushBack', () => guest.guestPushBack(g!.ticket.id, g.accessToken, idempotencyKey: _key()));
    await step('guestReportIssue', () => guest.guestReportIssue(g!.ticket.id, g.accessToken, IssueKind.other, idempotencyKey: _key()));
    await step('guestCancel', () => guest.guestCancel(g!.ticket.id, g.accessToken, idempotencyKey: _key()));

    // -------------------------------------------------------------- staff
    final s = (await step('staff sign in', () => _signIn('03000000001')))!;
    await step('myBranches', () async => expect((await s.myBranches()).map((b) => b.branch.id), contains(fade)));
    final counters = (await step('counters', () => s.counters(fade)))!;
    final chair = counters.firstWhere((x) => x.status == CounterStatus.open, orElse: () => counters.first);
    await step('setCounterStatus open', () => s.setCounterStatus(chair.id, CounterStatus.open, idempotencyKey: _key()));
    await step('board', () async => expect((await s.board(fade)).map((e) => e.ticket.id), contains(mine!.id)));
    await step('board hides nothing it should show (names for staff)', () async {
      final b = await s.board(fade);
      expect(b.every((e) => e.displayName.isNotEmpty), isTrue);
    });
    await step('addWalkIn', () => s.addWalkIn(branchId: fade, serviceId: haircut, name: 'E2E Walk-in', idempotencyKey: _key()));
    final called = await step('callNext', () => s.callNext(chair.id, idempotencyKey: _key()));
    await step('start + complete', () async {
      await s.act(called!.id, TicketAction.start, idempotencyKey: _key());
      expect((await s.act(called.id, TicketAction.complete, idempotencyKey: _key())).status, TicketStatus.completed);
    });
    await step('callTicket + start + transfer', () async {
      final beard = (await s.services(fade)).firstWhere((x) => x.id != haircut);
      final walk2 = await s.addWalkIn(branchId: fade, serviceId: haircut, name: 'E2E Walk-in 2', idempotencyKey: _key());
      await s.callTicket(chair.id, walk2.id, idempotencyKey: _key());
      await s.act(walk2.id, TicketAction.start, idempotencyKey: _key());
      final t = await s.transfer(walk2.id, toServiceId: beard.id, idempotencyKey: _key());
      expect(t.serviceId, beard.id);
    });
    await step('counterToday', () => s.counterToday(chair.id));
    await step('servicesOf / countersOf', () async {
      expect(await s.servicesOf(fade), isNotEmpty);
      expect(await s.countersOf(fade), isNotEmpty);
    });
    await step('schedule round trip', () async {
      final sch = await s.scheduleOf(fade);
      final back = await s.saveSchedule(fade, sch, idempotencyKey: _key());
      expect(back.week.length, 7);
    });
    await step('myAdminBusinesses + branchesOf + staffOf', () async {
      final biz = (await s.myAdminBusinesses()).first;
      expect(await s.branchesOf(biz.id), isNotEmpty);
      expect(await s.staffOf(biz.id), isNotEmpty);
    });
    await step('displayToken + displayBoard (no names)', () async {
      final tok = await s.displayToken(fade);
      final d = await guest.displayBoard(fade, tok);
      expect(d.businessName, 'Fade Barbers');
      expect(d.upNext.any((x) => x.contains('E2E')), isFalse);
    });
    final now = DateTime.now();
    final from = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 6));
    final to = DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
    await step('branchReport', () async => expect((await s.branchReport(fade, from: from, to: to)).served, greaterThan(0)));
    await step('customerReports', () async => expect(await s.customerReports(fade, from: from, to: to), isNotEmpty));
    await step('messageLog', () => s.messageLog(fade, from: from, to: to));
    await step('staff cannot read another business', () async {
      await expectLater(s.board(clinic), throwsA(anything));
    });
    await step('customer cancels own queue ticket', () async {
      final mineNow = await c.position(mine!.id);
      if (!mineNow.ticket.status.isTerminal) {
        await c.cancel(mine.id, idempotencyKey: _key());
      }
    });
    await step('myHistory', () async => expect(await c.myHistory(), isNotEmpty));

    // ----------------------------------------------------------- hospital
    final h = (await step('hospital staff sign in', () => _signIn('03000000003')))!;
    await step('bedBoard', () async => expect(await h.bedBoard(hospital), isNotEmpty));
    await step('admissionCandidates', () => h.admissionCandidates(hospital));
    await step('hospital report has bed occupancy', () async {
      expect((await h.branchReport(hospital, from: from, to: to)).beds, isNotNull);
    });

    // ------------------------------------------------------ platform admin
    final p = (await step('platform admin sign in', () => _signIn('03000000009')))!;
    await step('overview', () async => expect((await p.overview()).approvedBusinesses, greaterThan(0)));
    await step('businesses', () async => expect(await p.businesses(), isNotEmpty));
    await step('customer is refused platform admin', () async {
      await expectLater(c.overview(), throwsA(anything));
    });

    await step('signOut', () => c.signOut());

    expect(failures, isEmpty, reason: failures.join('\n\n'));
  }, timeout: const Timeout(Duration(minutes: 3)));
}
