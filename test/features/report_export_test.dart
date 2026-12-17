import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:queue/app/app.dart';
import 'package:queue/app/retry_policy.dart';
import 'package:queue/core/domain/reports.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';
import 'package:queue/core/fake_backend/fake_backend_provider.dart';
import 'package:queue/core/l10n/generated/app_localizations_en.dart';
import 'package:queue/core/utils/file_share.dart';
import 'package:queue/features/reports/presentation/report_export.dart';

final _l10n = AppLocalizationsEn();
final _now = DateTime(2026, 12, 17, 15, 30);

Future<BranchReport> _demoReport({String phone = fakeStaffPhone, String branchId = FakeBackend.demoBranchId}) async {
  final backend = FakeBackend(seedHistory: true);
  addTearDown(backend.dispose);
  return backend.actAs(phone, () {
    final today = DateTime(_now.year, _now.month, _now.day);
    return backend.branchReport(branchId, from: today.subtract(const Duration(days: 6)), to: today);
  });
}

BranchReport _tiny(List<ServiceStats> services) => BranchReport(
      from: DateTime(2026, 12, 17),
      to: DateTime(2026, 12, 17),
      totalTickets: 1,
      served: 1,
      noShows: 0,
      cancelled: 0,
      walkIns: 1,
      remoteJoins: 0,
      appointments: 0,
      arrivalsByHour: List.filled(24, 0),
      byDay: [DayStats(date: DateTime(2026, 12, 17), served: 1, noShows: 0)],
      byService: services,
    );

Future<(pw.Font, pw.Font)> _fonts() async => (
      pw.Font.ttf(ByteData.sublistView(await File('assets/fonts/NotoSans-Regular.ttf').readAsBytes())),
      pw.Font.ttf(ByteData.sublistView(await File('assets/fonts/NotoSans-Bold.ttf').readAsBytes())),
    );

void main() {
  setUpAll(() => initializeDateFormatting('en'));

  group('CSV', () {
    test('has every section, plain numbers and a UTF-8 BOM', () async {
      final r = await _demoReport();
      final e = ReportExport(_l10n, r, businessName: 'Fade Barbers', branchName: 'Gulberg', now: _now);
      final bytes = e.csvBytes();
      expect(bytes.take(3), [0xEF, 0xBB, 0xBF]);
      final csv = utf8.decode(bytes.sublist(3));
      for (final section in ['Summary', 'Served and no-shows per day', _l10n.byServiceTitle, _l10n.arrivalsByHourTitle]) {
        expect(csv, contains(section));
      }
      expect(csv, contains('${_l10n.kpiServed},${r.served}'));
      expect(csv, contains('${_l10n.exportTotalTickets},${r.totalTickets}'));
      expect(csv, contains('Avg wait (min)'));
      // One row per day, ISO dates.
      expect(RegExp(r'^2026-12-1\d,\d+,\d+$', multiLine: true).allMatches(csv).length, r.byDay.length);
      expect(e.fileName('csv'), 'report-fade-barbers-gulberg-2026-12-11_2026-12-17.csv');
    });

    test('quotes commas and quotes; defuses spreadsheet formulas', () {
      final r = _tiny(const [
        ServiceStats(serviceId: 's1', serviceName: 'Cut, "deluxe"', served: 1, noShows: 0),
        ServiceStats(serviceId: 's2', serviceName: '=HYPERLINK("x")', served: 0, noShows: 0),
      ]);
      final csv = ReportExport(_l10n, r, businessName: 'B', branchName: 'Main', now: _now).csv();
      expect(csv, contains('"Cut, ""deluxe"""'));
      expect(csv, contains('"\'=HYPERLINK(""x"")"'));
      expect(csv, isNot(contains('\n=HYPERLINK')));
    });

    test('hospital report adds bed numbers', () async {
      final r = await _demoReport(phone: fakeHospitalStaffPhone, branchId: FakeBackend.hospitalBranchId);
      final csv = ReportExport(_l10n, r, businessName: 'Green Valley', branchName: 'Main', now: _now).csv();
      expect(csv, contains('${_l10n.exportBeds},'));
      expect(csv, contains(_l10n.kpiAdmissions));
    });
  });

  group('PDF', () {
    test('is a valid PDF with the business name', () async {
      final r = await _demoReport();
      final e = ReportExport(_l10n, r, businessName: 'Fade Barbers', branchName: 'Gulberg', now: _now);
      final bytes = await e.pdfBytes(fonts: await _fonts());
      expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
      expect(bytes.length, greaterThan(5000));
    });

    test('an empty range still makes a PDF', () async {
      final empty = BranchReport(
        from: DateTime(2026, 12, 17),
        to: DateTime(2026, 12, 17),
        totalTickets: 0,
        served: 0,
        noShows: 0,
        cancelled: 0,
        walkIns: 0,
        remoteJoins: 0,
        appointments: 0,
        arrivalsByHour: List.filled(24, 0),
        byDay: const [],
        byService: const [],
      );
      final bytes = await ReportExport(_l10n, empty, businessName: 'B', branchName: 'Main', now: _now)
          .pdfBytes(fonts: await _fonts());
      expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
    });
  });

  testWidgets('admin exports CSV and PDF from Reports', (tester) async {
    tester.view.physicalSize = const Size(1300, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final backend = FakeBackend(seedHistory: true);
    addTearDown(backend.dispose);
    final shared = <(String, String, Uint8List)>[];
    await tester.pumpWidget(ProviderScope(
      retry: appRetry,
      overrides: [
        fakeBackendProvider.overrideWithValue(backend),
        fileSharerProvider.overrideWithValue((bytes, {required name, required mimeType, origin}) async {
          shared.add((name, mimeType, bytes));
        }),
      ],
      child: const QueueApp(),
    ));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('login.phone')), fakeStaffPhone);
    await tester.tap(find.byKey(const Key('login.submit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('login.code')), fakeOtpCode);
    await tester.tap(find.byKey(const Key('login.submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('staff.reports')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('reports.export')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('reports.export.csv')));
    await tester.pumpAndSettle();
    expect(shared.single.$1, startsWith('report-fade-barbers-'));
    expect(shared.single.$1, endsWith('.csv'));
    expect(shared.single.$2, 'text/csv');
    expect(utf8.decode(shared.single.$3.sublist(3)), contains('Summary'));

    await tester.tap(find.byKey(const Key('reports.export')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('reports.export.pdf')));
    // PDF fonts load from assets on a real async gap.
    await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 2)));
    await tester.pumpAndSettle();
    expect(shared, hasLength(2));
    expect(shared.last.$1, endsWith('.pdf'));
    expect(latin1.decode(shared.last.$3.sublist(0, 5)), '%PDF-');
  });
}
