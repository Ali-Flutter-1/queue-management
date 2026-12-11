import 'dart:math';

import 'package:queue_domain/entities.dart' as d;
import 'package:queue_domain/schedule.dart' as d;
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'core.dart';
import 'phone_auth.dart';

/// Development-only demo data matching the app's demo backend (AGENTS.md):
/// 03000000001 Fade Barbers admin, 03000000002 City Clinic admin,
/// 03000000003 Green Valley Hospital admin (triage + beds), 03000000009
/// platform admin, 03001234567 a customer with past visits. Runs only on an
/// empty database. Tests pass [walkIns] / [history] false for exact counts.
Future<void> seedDemoData(Session s, {bool walkIns = true, bool history = true}) async {
  if (await Business.db.count(s) > 0) return;
  final now = serverClock();
  final alwaysOpen = d.encodeSchedule(d.BranchSchedule.alwaysOpen());

  Future<AppUser> person(String phone, String? name, {bool platformAdmin = false}) async {
    final u = await findOrCreateUser(s, phone, name: name, platformAdmin: platformAdmin);
    return AppUser.db.updateRow(s, u.copyWith(name: name, signedInAt: now));
  }

  Future<(Business, Branch)> venue({
    required String name,
    required String slug,
    required String type,
    required Branch branch,
    required AppUser admin,
  }) async {
    final t = d.BusinessType.values.byName(type);
    final biz = await Business.db.insertRow(
      s,
      Business(
        name: name,
        slug: slug,
        type: type,
        status: 'approved',
        modules: [for (final m in d.defaultModulesFor(t)) m.name],
        ownerUserId: admin.id,
        createdAt: now,
      ),
    );
    final br = await Branch.db.insertRow(s, branch.copyWith(businessId: biz.id!, scheduleJson: alwaysOpen));
    await Membership.db.insertRow(s, Membership(userId: admin.id!, businessId: biz.id!, role: 'business_admin'));
    return (biz, br);
  }

  Future<Service> service(Branch br, String name, int avg,
          {double? price, int? maxQueue, int? slotMinutes, int slotCapacity = 1}) =>
      Service.db.insertRow(
        s,
        Service(
          businessId: br.businessId,
          branchId: br.id!,
          name: name,
          avgMinutes: avg,
          price: price,
          maxQueue: maxQueue,
          allowsAppointments: slotMinutes != null,
          slotMinutes: slotMinutes,
          slotCapacity: slotCapacity,
        ),
      );

  Future<Counter> counter(Branch br, String name, List<Service> svcs, {String status = 'closed', String kind = 'desk'}) =>
      Counter.db.insertRow(
        s,
        Counter(
            businessId: br.businessId,
            branchId: br.id!,
            name: name,
            status: status,
            kind: kind,
            serviceIds: [for (final x in svcs) x.id!]),
      );

  var token = <int, int>{};
  Future<Ticket> walkIn(Branch br, Service svc, String name, {int priority = 3, String status = 'WAITING', DateTime? at}) {
    token[br.id!] = (token[br.id!] ?? 0) + 1;
    final t = at ?? now;
    return Ticket.db.insertRow(
      s,
      Ticket(
        businessId: br.businessId,
        branchId: br.id!,
        serviceId: svc.id!,
        walkInName: name,
        source: 'staff',
        kind: 'queue',
        serviceDate: localDateOf(br, now),
        tokenNo: token[br.id!]!,
        status: status,
        priority: priority,
        queueEnteredAt: t,
        checkedInAt: t,
        createdAt: t,
      ),
    );
  }

  // ------------------------------------------------------ Fade Barbers
  final (_, fade) = await venue(
    name: 'Fade Barbers',
    slug: 'fade-barbers',
    type: 'barber',
    admin: await person('03000000001', 'Ali (owner)'),
    branch: Branch(
      businessId: 0,
      name: 'Gulberg',
      address: 'Main Boulevard, Gulberg, Lahore',
      lat: 31.5204,
      lng: 74.3587,
      // Demo: walk-ins and web guests with a phone get WhatsApp (FR-27).
      notifyChannel: 'whatsapp',
    ),
  );
  final haircut = await service(fade, 'Haircut', 20, price: 800, maxQueue: 30, slotMinutes: 30);
  final beard = await service(fade, 'Beard trim', 10, price: 400);
  final chair1 = await counter(fade, 'Chair 1', [haircut, beard], status: 'open', kind: 'chair');
  final chair2 = await counter(fade, 'Chair 2', [haircut], kind: 'chair');

  // ------------------------------------------------------- City Clinic
  final (_, clinic) = await venue(
    name: 'City Clinic',
    slug: 'city-clinic',
    type: 'clinic',
    admin: await person('03000000002', 'Dr. Ayesha'),
    branch: Branch(businessId: 0, name: 'Model Town', address: 'Link Road, Model Town, Lahore', lat: 31.4835, lng: 74.3240),
  );
  final opd = await service(clinic, 'General OPD', 12, price: 1500, slotMinutes: 15, slotCapacity: 2);
  final room1 = await counter(clinic, 'Dr. Room 1', [opd], status: 'open', kind: 'doctor');

  // ---------------------------------------------- Green Valley Hospital
  final hospitalAdmin = await person('03000000003', 'Dr. Hamid (admin)');
  final (_, hospital) = await venue(
    name: 'Green Valley Hospital',
    slug: 'green-valley-hospital',
    type: 'hospital',
    admin: hospitalAdmin,
    branch: Branch(
        businessId: 0, name: 'Main Campus', address: 'Canal Road, Lahore', lat: 31.4697, lng: 74.2728, noShowMinutes: 15),
  );
  final er = await service(hospital, 'Emergency', 15);
  final gp = await service(hospital, 'General OPD', 10, slotMinutes: 15, slotCapacity: 2);
  await counter(hospital, 'ER Bay 1', [er], status: 'open', kind: 'doctor');
  await counter(hospital, 'OPD Room 1', [gp], status: 'open', kind: 'doctor');
  final general = await Ward.db.insertRow(
      s, Ward(businessId: hospital.businessId, branchId: hospital.id!, name: 'General Ward', type: 'general'));
  final icu = await Ward.db.insertRow(s, Ward(businessId: hospital.businessId, branchId: hospital.id!, name: 'ICU', type: 'icu'));
  final beds = <String, Bed>{};
  for (var i = 1; i <= 6; i++) {
    beds['G-$i'] = await Bed.db.insertRow(s,
        Bed(businessId: hospital.businessId, wardId: general.id!, label: 'G-$i', status: i == 5 ? 'CLEANING' : 'AVAILABLE'));
  }
  for (var i = 1; i <= 3; i++) {
    await Bed.db.insertRow(
        s, Bed(businessId: hospital.businessId, wardId: icu.id!, label: 'ICU-$i', status: i == 3 ? 'MAINTENANCE' : 'AVAILABLE'));
  }
  // One admitted patient (seen in the ER earlier today) in G-2.
  final nadia = await walkIn(hospital, er, 'Nadia S.', priority: 2, status: 'COMPLETED', at: now.subtract(const Duration(hours: 3)));
  await Ticket.db.updateRow(
      s,
      nadia.copyWith(
        calledAt: now.subtract(const Duration(hours: 2, minutes: 50)),
        startedAt: now.subtract(const Duration(hours: 2, minutes: 50)),
        completedAt: now.subtract(const Duration(hours: 2, minutes: 20)),
      ));
  await BedAllocation.db.insertRow(
    s,
    BedAllocation(
      businessId: hospital.businessId,
      bedId: beds['G-2']!.id!,
      ticketId: nadia.id!,
      startedAt: now.subtract(const Duration(hours: 2)),
      assignedBy: hospitalAdmin.id!,
    ),
  );
  await Bed.db.updateRow(s, beds['G-2']!.copyWith(status: 'OCCUPIED'));

  await person('03000000009', 'Platform admin', platformAdmin: true);

  if (walkIns) {
    await walkIn(fade, haircut, 'Walk-in Bilal');
    await walkIn(fade, haircut, 'Walk-in Sara');
    await walkIn(hospital, er, 'Imran K.', priority: 2);
  }
  if (history) {
    await _seedHistory(s, now, await person('03001234567', null), [
      (fade, [haircut, haircut, beard], (Service svc, int i) => svc.id == beard.id || i.isEven ? chair1 : chair2),
      (clinic, [opd], (Service svc, int i) => room1),
    ]);
  }
}

/// 14 past days of finished tickets so reports have data (deterministic).
Future<void> _seedHistory(Session s, DateTime now, AppUser demoCustomer,
    List<(Branch, List<Service>, Counter Function(Service, int))> venues) async {
  final rnd = Random(7);
  // Relative weights per hour: busier late morning and early evening.
  const weights = [0, 0, 0, 0, 0, 0, 0, 0, 1, 3, 5, 7, 8, 6, 4, 4, 5, 7, 8, 6, 3, 1, 0, 0];
  final weighted = [for (var h = 0; h < 24; h++) for (var i = 0; i < weights[h]; i++) h];
  // Other customers in history are anonymous walk-ins or one placeholder app user.
  final regular = await findOrCreateUser(s, '03009999999', name: 'Regular');
  var n = 0;
  for (final (branch, services, counterFor) in venues) {
    final rows = <Ticket>[];
    for (var back = 14; back >= 1; back--) {
      final day = localDateOf(branch, now).subtract(Duration(days: back));
      final count = 12 + rnd.nextInt(18);
      for (var i = 0; i < count; i++) {
        n++;
        final svc = services[rnd.nextInt(services.length)];
        // Branch-local wall time → UTC instant.
        final entered = day
            .add(Duration(hours: weighted[rnd.nextInt(weighted.length)], minutes: rnd.nextInt(60)))
            .subtract(Duration(minutes: branch.utcOffsetMinutes));
        final roll = rnd.nextInt(100);
        final appointment = roll < 15;
        final isWalkIn = !appointment && roll < 60;
        final called = entered.add(Duration(minutes: 2 + rnd.nextInt(25)));
        final outcome = rnd.nextInt(100);
        final status = outcome < 84 ? 'COMPLETED' : (outcome < 94 ? 'NO_SHOW' : 'CANCELLED');
        final started = called.add(Duration(minutes: rnd.nextInt(3)));
        final promised = called.difference(entered).inMinutes * (0.7 + rnd.nextDouble() * 0.6);
        final c = counterFor(svc, i);
        rows.add(Ticket(
          businessId: branch.businessId,
          branchId: branch.id!,
          serviceId: svc.id!,
          customerId: isWalkIn ? null : (n % 20 == 0 ? demoCustomer.id : regular.id),
          walkInName: isWalkIn ? 'Walk-in' : null,
          source: isWalkIn ? 'staff' : 'app',
          kind: appointment ? 'appointment' : 'queue',
          serviceDate: day,
          tokenNo: i + 1,
          slotTime: appointment ? entered : null,
          status: status,
          queueEnteredAt: entered,
          checkedInAt: entered,
          calledAt: status == 'CANCELLED' ? null : called,
          startedAt: status == 'COMPLETED' ? started : null,
          counterId: status == 'CANCELLED' ? null : c.id,
          completedAt: status == 'COMPLETED'
              ? started.add(Duration(minutes: svc.avgMinutes - 5 + rnd.nextInt(11) + (c.name == 'Chair 2' ? 4 : 0)))
              : null,
          cancelledAt: status == 'CANCELLED' ? entered.add(const Duration(minutes: 5)) : null,
          // What we would have promised: the real wait ±30 %, shown ±20 %.
          etaMinAtJoin: appointment ? null : (promised * 0.8).floor(),
          etaMaxAtJoin: appointment ? null : (promised * 1.2).ceil(),
          createdAt: entered,
        ));
      }
    }
    await Ticket.db.insert(s, rows);
  }
}
