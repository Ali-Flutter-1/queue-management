import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/routes.dart';
import '../../../core/domain/appointments.dart';
import '../../../core/domain/reports.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/utils/clock.dart';
import '../../business_setup/presentation/business_setup_providers.dart';
import '../data/reports_providers.dart';
import 'report_charts.dart';

enum ReportRange { today, last7, last30 }

typedef _ReportQuery = ({String branchId, DateTime from, DateTime to});

final _reportProvider = FutureProvider.autoDispose.family<BranchReport, _ReportQuery>(
  (ref, q) => ref.watch(reportsRepositoryProvider).branchReport(q.branchId, from: q.from, to: q.to),
);

/// FR-22: branch reports for the business admin.
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key, required this.businessId});

  final String businessId;

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  ReportRange _range = ReportRange.last7;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = ref.read(clockProvider)();
    final today = dateOnly(now);
    final from = switch (_range) {
      ReportRange.today => today,
      ReportRange.last7 => DateTime(today.year, today.month, today.day - 6),
      ReportRange.last30 => DateTime(today.year, today.month, today.day - 29),
    };
    final branch = ref.watch(setupBranchProvider(widget.businessId));

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go(Routes.staff)),
        title: Text(l10n.reportsTitle),
      ),
      body: branch.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(failureMessage(l10n, e))),
        data: (br) {
          final report = ref.watch(_reportProvider((branchId: br.id, from: from, to: today)));
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(br.name, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              // Filters: one row above the charts.
              SegmentedButton<ReportRange>(
                key: const Key('reports.range'),
                segments: [
                  ButtonSegment(value: ReportRange.today, label: Text(l10n.rangeToday)),
                  ButtonSegment(value: ReportRange.last7, label: Text(l10n.range7Days)),
                  ButtonSegment(value: ReportRange.last30, label: Text(l10n.range30Days)),
                ],
                selected: {_range},
                onSelectionChanged: (s) => setState(() => _range = s.single),
              ),
              const SizedBox(height: 16),
              ...report.when(
                loading: () => [const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()))],
                error: (e, _) => [Text(failureMessage(l10n, e))],
                data: (r) => _content(context, r, now),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _content(BuildContext context, BranchReport r, DateTime now) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    String mins(Duration? d) => d == null ? l10n.noValue : l10n.minutesValue((d.inSeconds / 60).round());
    final pct = NumberFormat.percentPattern(l10n.localeName);

    return [
      LayoutBuilder(
        builder: (context, c) {
          final perRow = c.maxWidth > 700 ? 4 : 2;
          final w = (c.maxWidth - 8 * (perRow - 1)) / perRow;
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (key, label, value) in [
                ('served', l10n.kpiServed, '${r.served}'),
                ('wait', l10n.kpiAvgWait, mins(r.avgWait)),
                ('noShow', l10n.kpiNoShowRate, r.noShowRate == null ? l10n.noValue : pct.format(r.noShowRate)),
                ('service', l10n.kpiAvgService, mins(r.avgService)),
              ])
                SizedBox(width: w, child: StatTile(key: Key('reports.kpi.$key'), label: label, value: value)),
            ],
          );
        },
      ),
      const SizedBox(height: 8),
      Text(
        l10n.ticketMix(r.walkIns, r.remoteJoins, r.appointments, r.cancelled),
        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
      if (r.beds != null) ...[
        const SizedBox(height: 24),
        Text(l10n.bedsSection, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, c) {
            final perRow = c.maxWidth > 700 ? 4 : 2;
            final w = (c.maxWidth - 8 * (perRow - 1)) / perRow;
            final b = r.beds!;
            String hours(Duration? d) => d == null ? l10n.noValue : l10n.hoursValue((d.inMinutes / 60).toStringAsFixed(1));
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (key, label, value) in [
                  ('occupancy', l10n.kpiOccupancy, b.occupancyRate == null ? l10n.noValue : pct.format(b.occupancyRate)),
                  ('occupiedNow', l10n.kpiOccupiedNow, l10n.occupiedNowValue(b.occupiedNow, b.bedCount)),
                  ('admissions', l10n.kpiAdmissions, '${b.admissions}'),
                  ('avgStay', l10n.kpiAvgStay, hours(b.avgStay)),
                ])
                  SizedBox(width: w, child: StatTile(key: Key('reports.kpi.$key'), label: label, value: value)),
              ],
            );
          },
        ),
      ],
      const SizedBox(height: 24),
      if (r.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Center(child: Text(l10n.noDataForRange)),
        )
      else ...[
        ArrivalsByHourChart(report: r),
        const SizedBox(height: 32),
        if (r.byDay.length > 1) ...[
          DailyChart(report: r, now: now),
          const SizedBox(height: 32),
        ],
        Text(l10n.byServiceTitle, style: theme.textTheme.titleMedium),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            key: const Key('reports.byService'),
            columns: [
              DataColumn(label: Text(l10n.colService)),
              DataColumn(label: Text(l10n.colServed), numeric: true),
              DataColumn(label: Text(l10n.colNoShows), numeric: true),
              DataColumn(label: Text(l10n.colAvgWait), numeric: true),
              DataColumn(label: Text(l10n.colAvgService), numeric: true),
            ],
            rows: [
              for (final s in r.byService)
                DataRow(cells: [
                  DataCell(Text(s.serviceName)),
                  DataCell(Text('${s.served}')),
                  DataCell(Text('${s.noShows}')),
                  DataCell(Text(mins(s.avgWait))),
                  DataCell(Text(mins(s.avgService))),
                ]),
            ],
          ),
        ),
      ],
    ];
  }
}
