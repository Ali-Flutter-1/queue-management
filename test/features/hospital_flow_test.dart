import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queue/app/app.dart';
import 'package:queue/app/retry_policy.dart';
import 'package:queue/core/domain/bed_status.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';
import 'package:queue/core/fake_backend/fake_backend_provider.dart';

Future<FakeBackend> _start(WidgetTester tester, String phone) async {
  tester.view.physicalSize = const Size(1100, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final backend = FakeBackend();
  addTearDown(backend.dispose);
  await tester.pumpWidget(ProviderScope(
    retry: appRetry,
    overrides: [fakeBackendProvider.overrideWithValue(backend)],
    child: const QueueApp(),
  ));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('login.phone')), phone);
  await tester.tap(find.byKey(const Key('login.submit')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('login.code')), fakeOtpCode);
  await tester.tap(find.byKey(const Key('login.submit')));
  await tester.pumpAndSettle();
  return backend;
}

String _tile(WidgetTester tester, String key) => tester
    .widgetList<Text>(find.descendant(of: find.byKey(Key('beds.tile.$key')), matching: find.byType(Text)))
    .last
    .data!;

void main() {
  testWidgets('staff set a triage level from the console', (tester) async {
    final backend = await _start(tester, fakeHospitalStaffPhone);
    final imran = backend.tickets.values.firstWhere((t) => t.walkInName == 'Imran K.');
    expect(find.text('Imran K.'), findsOneWidget);
    expect(find.byKey(const Key('triageChip.2')), findsOneWidget);

    await tester.tap(find.byKey(Key('staff.entryMenu.${imran.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set triage level'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('triage.1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('triageChip.1')), findsOneWidget);
    expect(backend.tickets[imran.id]!.priority, 1);
  });

  testWidgets('bed board: admit, discharge, clean', (tester) async {
    final backend = await _start(tester, fakeHospitalStaffPhone);
    await tester.tap(find.byKey(const Key('staff.beds')));
    await tester.pumpAndSettle();
    expect(_tile(tester, 'available'), '6');
    expect(_tile(tester, 'occupied'), '1');
    expect(_tile(tester, 'cleaning'), '1');
    expect(find.text('Nadia S.'), findsOneWidget);

    // Admit Imran to G-1.
    await tester.tap(find.byKey(const Key('bed.bed-g1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bed.assign')));
    await tester.pumpAndSettle();
    final imran = backend.tickets.values.firstWhere((t) => t.walkInName == 'Imran K.');
    await tester.tap(find.byKey(Key('bed.candidate.${imran.id}')));
    await tester.pumpAndSettle();
    expect(find.text('Imran K.'), findsWidgets, reason: 'bed tile + triage panel');
    expect(_tile(tester, 'available'), '5');
    expect(_tile(tester, 'occupied'), '2');

    // Discharge Nadia from G-2 → cleaning → cleaned.
    await tester.tap(find.byKey(const Key('bed.bed-g2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bed.discharge')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bed.discharge.confirm')));
    await tester.pumpAndSettle();
    expect(backend.beds['bed-g2']!.status, BedStatus.cleaning);
    expect(find.text('Nadia S.'), findsNothing);

    await tester.tap(find.byKey(const Key('bed.bed-g2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bed.cleaned')));
    await tester.pumpAndSettle();
    expect(backend.beds['bed-g2']!.status, BedStatus.available);
  });

  testWidgets('admin adds a ward with beds in setup', (tester) async {
    final backend = await _start(tester, fakeHospitalStaffPhone);
    await tester.tap(find.byKey(const Key('staff.setup')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('setup.tab.wards')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('setup.addWard')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('ward.name')), 'Maternity');
    await tester.enterText(find.byKey(const Key('ward.count')), '2');
    await tester.enterText(find.byKey(const Key('ward.prefix')), 'M');
    await tester.tap(find.byKey(const Key('ward.save')));
    await tester.pumpAndSettle();
    expect(find.textContaining('M-1, M-2'), findsOneWidget);
    expect(backend.wards.values.map((w) => w.name), contains('Maternity'));
  });

  testWidgets('patient flags urgent; barber customers never see the button', (tester) async {
    final backend = await _start(tester, '03001234567');
    await tester.tap(find.byKey(const Key('home.branch.${FakeBackend.hospitalBranchId}')));
    await tester.pumpAndSettle();
    expect(find.textContaining('not an emergency service'), findsOneWidget);
    await tester.tap(find.byKey(const Key('branch.service.svc-er')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('branch.join')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('ticket.flagUrgent')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ticket.urgent.confirm')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ticket.urgentSent')), findsOneWidget);
    expect(backend.tickets.values.where((t) => t.urgentFlag), hasLength(1));
  });

  testWidgets('waitlist: free bed is held at once, then admit the held patient', (tester) async {
    final backend = await _start(tester, fakeHospitalStaffPhone);
    await tester.tap(find.byKey(const Key('staff.beds')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('ward.addWaitlist.ward-icu')));
    await tester.pumpAndSettle();
    final imran = backend.tickets.values.firstWhere((t) => t.walkInName == 'Imran K.');
    await tester.tap(find.byKey(Key('bed.candidate.${imran.id}')));
    await tester.pumpAndSettle();
    expect(find.text('Held for Imran K.'), findsOneWidget);
    expect(find.text('Bed ICU-1 held'), findsOneWidget);

    await tester.tap(find.byKey(const Key('bed.bed-icu1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bed.admitReserved')));
    await tester.pumpAndSettle();
    expect(backend.beds['bed-icu1']!.status, BedStatus.occupied);
    expect(find.text('Held for Imran K.'), findsNothing);
  });

  testWidgets('hospital report shows a Beds section', (tester) async {
    await _start(tester, fakeHospitalStaffPhone);
    await tester.tap(find.byKey(const Key('staff.reports')));
    await tester.pumpAndSettle();
    expect(find.text('Beds'), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('reports.kpi.occupiedNow')), matching: find.text('1/9')),
        findsOneWidget);
  });
}

