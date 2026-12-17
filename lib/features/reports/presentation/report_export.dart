import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/domain/entities.dart' show slugify;
import '../../../core/domain/reports.dart';
import '../../../core/l10n/generated/app_localizations.dart';

/// FR-22 export (ADR-047). Built in the app from the report the server already
/// computed, so the file always matches the screen. Reports hold counts and
/// times only: no customer names or phone numbers.
class ReportExport {
  ReportExport(this.l10n, this.report, {required this.businessName, required this.branchName, required this.now});

  final AppLocalizations l10n;
  final BranchReport report;
  final String businessName;
  final String branchName;
  final DateTime now;

  late final _date = DateFormat.yMMMd(l10n.localeName);
  late final _whole = NumberFormat.decimalPattern(l10n.localeName);
  late final _pct = NumberFormat.percentPattern(l10n.localeName);

  /// `report-fade-barbers-gulberg-2026-12-11_2026-12-17.csv`
  String fileName(String ext) {
    String d(DateTime x) => DateFormat('yyyy-MM-dd').format(x);
    final slug = slugify('$businessName $branchName');
    final range = report.from == report.to ? d(report.from) : '${d(report.from)}_${d(report.to)}';
    return 'report-${slug.isEmpty ? 'branch' : slug}-$range.$ext';
  }

  String get periodLabel => report.from == report.to
      ? _date.format(report.from)
      : '${_date.format(report.from)} – ${_date.format(report.to)}';

  // ------------------------------------------------------------------ CSV

  /// UTF-8 with a byte-order mark so Excel shows non-English text correctly.
  Uint8List csvBytes() => Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode(csv())]);

  /// Sections separated by a blank line. Numbers are plain (minutes, Rs,
  /// percent) so they can be summed and charted in a spreadsheet.
  String csv() {
    final r = report;
    final rows = <List<Object?>>[
      [l10n.exportSummary],
      [l10n.exportBranch, '$businessName · $branchName'],
      [l10n.exportPeriod, _isoDate(r.from), _isoDate(r.to)],
      for (final (label, value) in _summaryRaw()) [label, value],
      [],
      [l10n.dailyTitle],
      [l10n.colDay, l10n.colServed, l10n.colNoShows],
      for (final d in r.byDay) [_isoDate(d.date), d.served, d.noShows],
      [],
      [l10n.byServiceTitle],
      [
        l10n.colService,
        l10n.colServed,
        l10n.colNoShows,
        l10n.exportMinutes(l10n.colAvgWait),
        l10n.exportMinutes(l10n.colAvgService),
        l10n.exportRevenueRs(l10n.colRevenue),
      ],
      for (final s in r.byService)
        [s.serviceName, s.served, s.noShows, _minutes(s.avgWait), _minutes(s.avgService), s.revenue.round()],
      if (r.byCounter.isNotEmpty) ...[
        [],
        [l10n.staffSection],
        [
          l10n.colStaff,
          l10n.colServed,
          l10n.colNoShows,
          l10n.exportMinutes(l10n.colAvgService),
          l10n.exportSpeedRatio,
          l10n.exportRevenueRs(l10n.colRevenue),
        ],
        for (final c in r.byCounter)
          [c.counterName, c.served, c.noShows, _minutes(c.avgService), c.speed?.toStringAsFixed(2), c.revenue.round()],
      ],
      [],
      [l10n.arrivalsByHourTitle],
      [l10n.exportHour, l10n.exportArrivals, l10n.kpiLeftWithoutService],
      for (var h = 0; h < 24; h++)
        [_hour(h), r.arrivalsByHour[h], r.leftByHour.length > h ? r.leftByHour[h] : 0],
    ];
    return rows.map((row) => row.map(_csvCell).join(',')).join('\r\n');
  }

  List<(String, Object?)> _summaryRaw() {
    final r = report;
    final beds = r.beds;
    return [
      (l10n.exportTotalTickets, r.totalTickets),
      (l10n.kpiServed, r.served),
      (l10n.colNoShows, r.noShows),
      (l10n.exportCancelled, r.cancelled),
      (l10n.exportWalkIns, r.walkIns),
      (l10n.exportJoinedOnline, r.remoteJoins),
      (l10n.exportAppointments, r.appointments),
      (l10n.exportMinutes(l10n.kpiAvgWait), _minutes(r.avgWait)),
      (l10n.exportMinutes(l10n.kpiAvgService), _minutes(r.avgService)),
      (l10n.exportRevenueRs(l10n.kpiRevenue), r.revenue.round()),
      (l10n.kpiLeftWithoutService, r.leftWithoutService),
      (l10n.exportPercent(l10n.exportWalkAwayRate), _percent(r.walkAwayRate)),
      (l10n.exportPercent(l10n.kpiNoShowRate), _percent(r.noShowRate)),
      (l10n.exportPeakHour, r.peakHour == null ? null : _hour(r.peakHour!)),
      (l10n.exportEtaSamples, r.etaSamples),
      (l10n.exportPercent(l10n.kpiEtaOnTarget), _percent(r.etaWithinRange)),
      (l10n.exportMinutes(l10n.kpiEtaError), _minutes(r.etaMeanAbsError)),
      if (beds != null) ...[
        (l10n.exportBeds, beds.bedCount),
        (l10n.kpiOccupiedNow, beds.occupiedNow),
        (l10n.kpiAdmissions, beds.admissions),
        (l10n.exportPercent(l10n.kpiOccupancy), _percent(beds.occupancyRate)),
        (l10n.exportHours(l10n.kpiAvgStay), beds.avgStay == null ? null : (beds.avgStay!.inMinutes / 60).toStringAsFixed(1)),
      ],
    ];
  }

  static String _isoDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
  static String _hour(int h) => '${h.toString().padLeft(2, '0')}:00';
  static String? _minutes(Duration? d) => d == null ? null : (d.inSeconds / 60).toStringAsFixed(1);
  static String? _percent(double? v) => v == null ? null : (v * 100).toStringAsFixed(1);

  /// RFC 4180 quoting, and text that a spreadsheet would run as a formula
  /// (`=`, `+`, `-`, `@` …) is prefixed with `'` (names are typed by users).
  static String _csvCell(Object? v) {
    if (v == null) return '';
    if (v is num) return '$v';
    var s = '$v';
    if (s.isNotEmpty && '=+-@\t\r'.contains(s[0])) s = "'$s";
    if (s.contains(RegExp('[",\r\n]'))) s = '"${s.replaceAll('"', '""')}"';
    return s;
  }

  // ------------------------------------------------------------------ PDF

  static Future<(pw.Font, pw.Font)> loadFonts() async => (
        pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSans-Regular.ttf')),
        pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSans-Bold.ttf')),
      );

  /// A4, one or more pages: header, key numbers, then the same tables as the
  /// screen. [fonts] default to the bundled Noto Sans.
  Future<Uint8List> pdfBytes({(pw.Font, pw.Font)? fonts}) async {
    final (regular, bold) = fonts ?? await loadFonts();
    final r = report;
    final doc = pw.Document(title: '${l10n.reportsTitle} · $businessName · $branchName', author: businessName);
    const ink = PdfColor.fromInt(0xFF1B2B28);
    const muted = PdfColor.fromInt(0xFF5C6B68);
    const accent = PdfColor.fromInt(0xFF1F6F62);
    const soft = PdfColor.fromInt(0xFFE6F2EF);
    const line = PdfColor.fromInt(0xFFD5DEDB);

    String mins(Duration? d) => d == null ? l10n.noValue : l10n.minutesValue((d.inSeconds / 60).round());
    String money(num v) => l10n.priceLabel(_whole.format(v.round()));
    String pct(double? v) => v == null ? l10n.noValue : _pct.format(v);
    String speed(double? s) {
      if (s == null) return l10n.noValue;
      final diff = ((1 - s) * 100).round();
      if (diff.abs() < 3) return l10n.speedAverage;
      return diff > 0 ? l10n.speedFaster('$diff%') : l10n.speedSlower('${-diff}%');
    }

    pw.Widget heading(String text) => pw.Padding(
          padding: const pw.EdgeInsets.only(top: 18, bottom: 6),
          child: pw.Text(text, style: pw.TextStyle(font: bold, fontSize: 13, color: ink)),
        );

    pw.Widget table(List<String> header, List<List<String>> rows, {Set<int> left = const {0}}) => pw.TableHelper.fromTextArray(
          headers: header,
          data: rows,
          border: const pw.TableBorder(horizontalInside: pw.BorderSide(color: line, width: 0.5)),
          headerStyle: pw.TextStyle(font: bold, fontSize: 9, color: ink),
          headerDecoration: const pw.BoxDecoration(color: soft),
          cellStyle: pw.TextStyle(font: regular, fontSize: 9, color: ink),
          cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          cellAlignments: {
            for (var i = 0; i < header.length; i++) i: left.contains(i) ? pw.Alignment.centerLeft : pw.Alignment.centerRight,
          },
          headerAlignments: {
            for (var i = 0; i < header.length; i++) i: left.contains(i) ? pw.Alignment.centerLeft : pw.Alignment.centerRight,
          },
        );

    final kpis = <(String, String)>[
      (l10n.kpiServed, _whole.format(r.served)),
      (l10n.kpiAvgWait, mins(r.avgWait)),
      (l10n.kpiAvgService, mins(r.avgService)),
      (l10n.kpiRevenue, money(r.revenue)),
      (l10n.kpiLeftWithoutService, r.walkAwayRate == null ? l10n.noValue : '${pct(r.walkAwayRate)} (${r.leftWithoutService})'),
      (l10n.kpiNoShowRate, pct(r.noShowRate)),
      (l10n.exportTotalTickets, _whole.format(r.totalTickets)),
      (l10n.exportPeakHour, r.peakHour == null ? l10n.noValue : _hour(r.peakHour!)),
      if (r.etaSamples > 0) (l10n.kpiEtaOnTarget, pct(r.etaWithinRange)),
    ];

    pw.Widget kpiTile((String, String) k) => pw.Container(
          width: 160,
          padding: const pw.EdgeInsets.all(8),
          decoration: pw.BoxDecoration(border: pw.Border.all(color: line, width: 0.7), borderRadius: pw.BorderRadius.circular(4)),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(k.$1, style: pw.TextStyle(font: regular, fontSize: 8, color: muted)),
              pw.SizedBox(height: 2),
              pw.Text(k.$2, style: pw.TextStyle(font: bold, fontSize: 13, color: ink)),
            ],
          ),
        );

    final beds = r.beds;
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        theme: pw.ThemeData.withFont(base: regular, bold: bold),
        header: (context) => context.pageNumber == 1
            ? pw.SizedBox()
            : pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 8),
                child: pw.Text('$businessName · $branchName · $periodLabel',
                    style: pw.TextStyle(font: regular, fontSize: 8, color: muted)),
              ),
        footer: (context) => pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('${l10n.exportGenerated(DateFormat.yMMMd(l10n.localeName).add_jm().format(now))} · ${l10n.appTitle}',
                style: pw.TextStyle(font: regular, fontSize: 7, color: muted)),
            pw.Text('${context.pageNumber} / ${context.pagesCount}',
                style: pw.TextStyle(font: regular, fontSize: 7, color: muted)),
          ],
        ),
        build: (context) => [
          pw.Text(l10n.reportsTitle.toUpperCase(),
              style: pw.TextStyle(font: bold, fontSize: 9, color: accent, letterSpacing: 1)),
          pw.SizedBox(height: 4),
          pw.Text('$businessName · $branchName', style: pw.TextStyle(font: bold, fontSize: 20, color: ink)),
          pw.SizedBox(height: 2),
          pw.Text(periodLabel, style: pw.TextStyle(font: regular, fontSize: 11, color: muted)),
          pw.SizedBox(height: 14),
          if (r.isEmpty)
            pw.Text(l10n.noDataForRange, style: pw.TextStyle(font: regular, fontSize: 11, color: muted))
          else ...[
            pw.Wrap(spacing: 8, runSpacing: 8, children: kpis.map(kpiTile).toList()),
            pw.SizedBox(height: 6),
            pw.Text(l10n.ticketMix(r.walkIns, r.remoteJoins, r.appointments, r.cancelled),
                style: pw.TextStyle(font: regular, fontSize: 9, color: muted)),
            heading(l10n.byServiceTitle),
            table(
              [l10n.colService, l10n.colServed, l10n.colNoShows, l10n.colAvgWait, l10n.colAvgService, l10n.colRevenue],
              [
                for (final s in r.byService)
                  [s.serviceName, '${s.served}', '${s.noShows}', mins(s.avgWait), mins(s.avgService), money(s.revenue)],
              ],
            ),
            if (r.byCounter.isNotEmpty) ...[
              heading(l10n.staffSection),
              table(
                [l10n.colStaff, l10n.colServed, l10n.colNoShows, l10n.colAvgService, l10n.colSpeed, l10n.colRevenue],
                [
                  for (final c in r.byCounter)
                    [c.counterName, '${c.served}', '${c.noShows}', mins(c.avgService), speed(c.speed), money(c.revenue)],
                ],
              ),
            ],
            if (beds != null) ...[
              heading(l10n.bedsSection),
              pw.Wrap(spacing: 8, runSpacing: 8, children: [
                kpiTile((l10n.kpiOccupancy, pct(beds.occupancyRate))),
                kpiTile((l10n.kpiOccupiedNow, '${beds.occupiedNow} / ${beds.bedCount}')),
                kpiTile((l10n.kpiAdmissions, '${beds.admissions}')),
                kpiTile((
                  l10n.kpiAvgStay,
                  beds.avgStay == null ? l10n.noValue : l10n.hoursValue((beds.avgStay!.inMinutes / 60).toStringAsFixed(1)),
                )),
              ]),
            ],
            heading(l10n.dailyTitle),
            table(
              [l10n.colDay, l10n.colServed, l10n.colNoShows],
              [for (final d in r.byDay) [_date.format(d.date), '${d.served}', '${d.noShows}']],
            ),
            heading(l10n.arrivalsByHourTitle),
            table(
              [l10n.exportHour, l10n.exportArrivals, l10n.kpiLeftWithoutService],
              [
                for (var h = 0; h < 24; h++)
                  if (r.arrivalsByHour[h] > 0 || (r.leftByHour.length > h && r.leftByHour[h] > 0))
                    [_hour(h), '${r.arrivalsByHour[h]}', '${r.leftByHour.length > h ? r.leftByHour[h] : 0}'],
              ],
            ),
          ],
          pw.SizedBox(height: 16),
          pw.Text(l10n.exportNoPersonalData, style: pw.TextStyle(font: regular, fontSize: 8, color: muted)),
        ],
      ),
    );
    return doc.save();
  }
}
