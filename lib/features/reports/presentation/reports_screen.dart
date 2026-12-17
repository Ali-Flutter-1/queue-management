import '../../../app/error_view.dart';
import '../../../app/skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/domain/issue_report.dart';
import '../../../app/theme.dart';
import '../../../core/domain/appointments.dart';
import '../../../core/domain/reports.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';
import '../../../core/utils/clock.dart';
import '../../business_setup/presentation/business_setup_providers.dart';
import '../../staff_console/presentation/staff_shell.dart';
import '../data/reports_providers.dart';
import 'report_charts.dart';
import 'report_export_button.dart';

enum ReportRange { today, last7, last30, custom }

typedef _ReportQuery = ({String branchId, DateTime from, DateTime to});

final _reportProvider = FutureProvider.autoDispose.family<BranchReport, _ReportQuery>(
  (ref, q) => ref.watch(reportsRepositoryProvider).branchReport(q.branchId, from: q.from, to: q.to),
);

final _issuesProvider = FutureProvider.autoDispose.family<List<IssueReport>, _ReportQuery>(
  (ref, q) => ref.watch(reportsRepositoryProvider).customerReports(q.branchId, from: q.from, to: q.to),
);

/// FR-22 / FR-34 reports (business admin), Stitch "Reports & Analytics" design.
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key, required this.businessId});

  final String businessId;

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  ReportRange _range = ReportRange.last7;
  DateTimeRange? _custom;

  @override
  Widget build(BuildContext context) {
    return StaffShell(
      tab: StaffSection.reports,
      businessId: widget.businessId,
      builder: (context, sb) => _body(context),
    );
  }

  Widget _body(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final now = ref.read(clockProvider)();
    final today = dateOnly(now);
    final (from, to) = switch (_range) {
      ReportRange.today => (today, today),
      ReportRange.last7 => (DateTime(today.year, today.month, today.day - 6), today),
      ReportRange.last30 => (DateTime(today.year, today.month, today.day - 29), today),
      ReportRange.custom => (dateOnly(_custom!.start), dateOnly(_custom!.end)),
    };
    final branch = ref.watch(setupBranchProvider(widget.businessId));

    return branch.when(
      loading: () => const LoadingSkeleton(),
      error: (e, _) => ErrorRetryView(error: e, onRetry: () => ref.invalidate(setupBranchProvider(widget.businessId))),
      data: (br) {
        final report = ref.watch(_reportProvider((branchId: br.id, from: from, to: to)));
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 10,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.reportsTitle.toUpperCase(),
                        style: theme.textTheme.labelSmall
                            ?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w700, letterSpacing: 1)),
                    Text('${l10n.performanceOverview} · ${br.name}', style: theme.textTheme.headlineSmall),
                  ],
                ),
                // Filters: one row above the charts.
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SegmentedButton<ReportRange>(
                      key: const Key('reports.range'),
                      showSelectedIcon: false,
                      emptySelectionAllowed: true,
                      style: SegmentedButton.styleFrom(
                        selectedBackgroundColor: theme.colorScheme.primary,
                        selectedForegroundColor: Theme.of(context).colorScheme.onPrimary,
                      ),
                      segments: [
                        ButtonSegment(value: ReportRange.today, label: Text(l10n.rangeToday)),
                        ButtonSegment(value: ReportRange.last7, label: Text(l10n.range7Days)),
                        ButtonSegment(value: ReportRange.last30, label: Text(l10n.range30Days)),
                      ],
                      selected: _range == ReportRange.custom ? {} : {_range},
                      onSelectionChanged: (s) {
                        if (s.isNotEmpty) setState(() => _range = s.single);
                      },
                    ),
                    OutlinedButton.icon(
                      key: const Key('reports.customRange'),
                      icon: const Icon(Icons.date_range, size: 18),
                      label: Text(_range == ReportRange.custom
                          ? '${DateFormat.MMMd(l10n.localeName).format(from)} – ${DateFormat.MMMd(l10n.localeName).format(to)}'
                          : l10n.customRange),
                      onPressed: () async {
                        final picked = await showDateRangePicker(
                          context: context,
                          firstDate: today.subtract(const Duration(days: 365)),
                          lastDate: today,
                          initialDateRange: DateTimeRange(start: from, end: to),
                        );
                        if (picked != null) {
                          setState(() {
                            _custom = picked;
                            _range = ReportRange.custom;
                          });
                        }
                      },
                    ),
                    ReportExportButton(
                      report: report.value,
                      businessName: ref.watch(setupBusinessProvider(widget.businessId)).value?.name ?? '',
                      branchName: br.name,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...report.when(
              loading: () => [const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()))],
              error: (e, _) => [ErrorRetryView(error: e, onRetry: () => ref.invalidate(_reportProvider((branchId: br.id, from: from, to: to))))],
              data: (r) => _content(context, r, now),
            ),
            if (report.hasValue)
              _CustomerReportsCard(
                reports: ref.watch(_issuesProvider((branchId: br.id, from: from, to: to))),
              ),
          ],
        );
      },
    );
  }

  List<Widget> _content(BuildContext context, BranchReport r, DateTime now) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    String mins(Duration? d) => d == null ? l10n.noValue : l10n.minutesValue((d.inSeconds / 60).round());
    final pct = NumberFormat.percentPattern(l10n.localeName);
    final whole = NumberFormat.decimalPattern(l10n.localeName);
    String money(num v) => l10n.priceLabel(whole.format(v.round()));
    String speed(double? s) {
      if (s == null) return l10n.noValue;
      final diff = ((1 - s) * 100).round();
      if (diff.abs() < 3) return l10n.speedAverage;
      return diff > 0 ? l10n.speedFaster('$diff%') : l10n.speedSlower('${-diff}%');
    }

    final kpis = [
      ('served', l10n.kpiServed, '${r.served}', Icons.how_to_reg_outlined),
      ('wait', l10n.kpiAvgWait, mins(r.avgWait), Icons.hourglass_bottom),
      ('service', l10n.kpiAvgService, mins(r.avgService), Icons.content_cut),
      ('revenue', l10n.kpiRevenue, money(r.revenue), Icons.payments_outlined),
      (
        'left',
        l10n.kpiLeftWithoutService,
        r.walkAwayRate == null ? l10n.noValue : '${pct.format(r.walkAwayRate)} (${r.leftWithoutService})',
        Icons.directions_walk,
      ),
      ('noShow', l10n.kpiNoShowRate, r.noShowRate == null ? l10n.noValue : pct.format(r.noShowRate), Icons.person_off_outlined),
    ];

    final serviceTable = _TableCard(
      title: l10n.byServiceTitle,
      icon: Icons.category_outlined,
      table: DataTable(
        key: const Key('reports.byService'),
        headingRowColor: WidgetStatePropertyAll(context.tones.infoSoft.withValues(alpha: 0.6)),
        columns: [
          DataColumn(label: Text(l10n.colService)),
          DataColumn(label: Text(l10n.colServed), numeric: true),
          DataColumn(label: Text(l10n.colNoShows), numeric: true),
          DataColumn(label: Text(l10n.colAvgWait), numeric: true),
          DataColumn(label: Text(l10n.colAvgService), numeric: true),
          DataColumn(label: Text(l10n.colRevenue), numeric: true),
        ],
        rows: [
          for (final s in r.byService)
            DataRow(cells: [
              DataCell(Text(s.serviceName, style: const TextStyle(fontWeight: FontWeight.w600))),
              DataCell(Text('${s.served}')),
              DataCell(Text('${s.noShows}')),
              DataCell(Text(mins(s.avgWait))),
              DataCell(Text(mins(s.avgService))),
              DataCell(Text(money(s.revenue), style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w700))),
            ]),
        ],
      ),
    );

    final staffTable = r.byCounter.isEmpty
        ? null
        : _TableCard(
            title: l10n.staffSection,
            icon: Icons.badge_outlined,
            table: DataTable(
              key: const Key('reports.byCounter'),
              headingRowColor: WidgetStatePropertyAll(context.tones.infoSoft.withValues(alpha: 0.6)),
              columns: [
                DataColumn(label: Text(l10n.colStaff)),
                DataColumn(label: Text(l10n.colServed), numeric: true),
                DataColumn(label: Text(l10n.colAvgService), numeric: true),
                DataColumn(label: Text(l10n.colSpeed)),
                DataColumn(label: Text(l10n.colNoShows), numeric: true),
                DataColumn(label: Text(l10n.colRevenue), numeric: true),
              ],
              rows: [
                for (final c in r.byCounter)
                  DataRow(cells: [
                    DataCell(Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 13,
                          backgroundColor: context.tones.tealSoft,
                          child: Text(c.counterName.characters.first,
                              style: TextStyle(fontSize: 12, color: theme.colorScheme.primary)),
                        ),
                        const SizedBox(width: 8),
                        Text(c.counterName, style: const TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    )),
                    DataCell(Text('${c.served}')),
                    DataCell(Text(mins(c.avgService))),
                    DataCell(Text(speed(c.speed))),
                    DataCell(Text('${c.noShows}')),
                    DataCell(Text(money(c.revenue))),
                  ]),
              ],
            ),
          );

    final outcomes = _OutcomeCard(report: r);
    final precision = r.etaSamples == 0
        ? null
        : Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.etaSection, style: theme.textTheme.titleMedium),
                  Text(l10n.etaSamples(r.etaSamples), style: theme.textTheme.bodySmall),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: StatTile(
                          key: const Key('reports.kpi.etaOnTarget'),
                          label: l10n.kpiEtaOnTarget,
                          value: pct.format(r.etaWithinRange),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: StatTile(key: const Key('reports.kpi.etaError'), label: l10n.kpiEtaError, value: mins(r.etaMeanAbsError)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );

    final arrivals = Card(
      child: Padding(padding: const EdgeInsets.all(16), child: ArrivalsByHourChart(report: r)),
    );

    return [
      if (r.avgWaitBeforeLeaving != null && r.walkOutPeakHour != null) ...[
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.tones.amberSoft,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: context.tones.amber.withValues(alpha: 0.5)),
          ),
          child: Row(
            children: [
              CircleAvatar(backgroundColor: context.tones.amber, child: Icon(Icons.lightbulb_outline, color: Colors.black87)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.walkOutInsightTitle.toUpperCase(),
                        style: theme.textTheme.labelSmall
                            ?.copyWith(color: context.tones.amberInk, fontWeight: FontWeight.w800, letterSpacing: 1)),
                    Text(
                      l10n.walkOutInsight(
                          (r.avgWaitBeforeLeaving!.inSeconds / 60).round(), formatMinutes(r.walkOutPeakHour! * 60)),
                      key: const Key('reports.leftAfterWaiting'),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
      ],
      LayoutBuilder(
        builder: (context, c) {
          final perRow = c.maxWidth > 1000 ? 6 : (c.maxWidth > 600 ? 3 : 2);
          final w = (c.maxWidth - 8 * (perRow - 1)) / perRow;
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (key, label, value, icon) in kpis)
                SizedBox(width: w, child: StatTile(key: Key('reports.kpi.$key'), label: label, value: value, icon: icon)),
            ],
          );
        },
      ),
      const SizedBox(height: 8),
      Text(
        l10n.ticketMix(r.walkIns, r.remoteJoins, r.appointments, r.cancelled),
        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
      const SizedBox(height: 14),
      if (r.isEmpty)
        Padding(padding: const EdgeInsets.symmetric(vertical: 32), child: Center(child: Text(l10n.noDataForRange)))
      else
        LayoutBuilder(
          builder: (context, c) {
            final wide = c.maxWidth >= 1000;
            final side = [outcomes, ?precision];
            final daily = r.byDay.length > 1
                ? Card(child: Padding(padding: const EdgeInsets.all(16), child: DailyChart(report: r, now: now)))
                : null;
            if (wide) {
              return Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: arrivals),
                      const SizedBox(width: 12),
                      Expanded(flex: 2, child: Column(children: side)),
                    ],
                  ),
                  ?daily,
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: serviceTable),
                      if (staffTable != null) ...[const SizedBox(width: 12), Expanded(child: staffTable)],
                    ],
                  ),
                  if (r.beds != null) _BedsSection(report: r),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [arrivals, ...side, ?daily, serviceTable, ?staffTable, if (r.beds != null) _BedsSection(report: r)],
            );
          },
        ),
    ];
  }
}

class _TableCard extends StatelessWidget {
  const _TableCard({required this.title, required this.icon, required this.table});

  final String title;
  final IconData icon;
  final Widget table;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  CircleAvatar(radius: 16, backgroundColor: context.tones.infoSoft, child: Icon(icon, size: 18, color: context.tones.info)),
                  const SizedBox(width: 10),
                  Text(title, style: theme.textTheme.titleMedium),
                ],
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(scrollDirection: Axis.horizontal, child: table),
          ],
        ),
      ),
    );
  }
}

/// Served / left / no-show shares as labelled bars (no colour-only meaning).
class _OutcomeCard extends StatelessWidget {
  const _OutcomeCard({required this.report});

  final BranchReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final r = report;
    final left = r.leftWithoutService - r.noShows;
    final total = r.served + r.leftWithoutService;
    final pct = NumberFormat.percentPattern(l10n.localeName);
    Widget bar(String label, int n, Color color) {
      final share = total == 0 ? 0.0 : n / total;
      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.circle, size: 10, color: color),
                const SizedBox(width: 6),
                Expanded(child: Text(label, style: theme.textTheme.bodySmall)),
                Text('$n (${pct.format(share)})', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: share,
                minHeight: 8,
                color: color,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
          ],
        ),
      );
    }

    return Card(
      key: const Key('reports.outcomes'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(l10n.outcomeTitle, style: theme.textTheme.titleMedium)),
                Text(l10n.outcomeTotal(total), style: theme.textTheme.bodySmall),
              ],
            ),
            bar(l10n.outcomeServed, r.served, ChartColors.series1(context)),
            bar(l10n.outcomeLeft, left, ChartColors.series2(context)),
            bar(l10n.outcomeNoShow, r.noShows, theme.colorScheme.outline),
          ],
        ),
      ),
    );
  }
}

class _BedsSection extends StatelessWidget {
  const _BedsSection({required this.report});

  final BranchReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final b = report.beds!;
    final pct = NumberFormat.percentPattern(l10n.localeName);
    String hours(Duration? d) => d == null ? l10n.noValue : l10n.hoursValue((d.inMinutes / 60).toStringAsFixed(1));
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.bedsSection, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (key, label, value) in [
                ('occupancy', l10n.kpiOccupancy, b.occupancyRate == null ? l10n.noValue : pct.format(b.occupancyRate)),
                ('occupiedNow', l10n.kpiOccupiedNow, l10n.occupiedNowValue(b.occupiedNow, b.bedCount)),
                ('admissions', l10n.kpiAdmissions, '${b.admissions}'),
                ('avgStay', l10n.kpiAvgStay, hours(b.avgStay)),
              ])
                SizedBox(width: 180, child: StatTile(key: Key('reports.kpi.$key'), label: label, value: value)),
            ],
          ),
        ],
      ),
    );
  }
}

/// FR-36: what customers reported, by token number only.
class _CustomerReportsCard extends StatelessWidget {
  const _CustomerReportsCard({required this.reports});

  final AsyncValue<List<IssueReport>> reports;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final fmt = DateFormat.MMMd(l10n.localeName).add_jm();
    final list = reports.value ?? const <IssueReport>[];
    return Card(
      key: const Key('reports.customerReports'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: context.tones.amberSoft,
                child: Icon(Icons.report_outlined, size: 18, color: context.tones.amberInk),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(l10n.customerReportsTitle, style: theme.textTheme.titleMedium)),
              if (list.isNotEmpty) Pill(label: '${list.length}'),
            ]),
            const SizedBox(height: 8),
            if (reports.hasError)
              Text(failureMessage(l10n, reports.error!))
            else if (list.isEmpty)
              Text(l10n.noCustomerReports, style: theme.textTheme.bodySmall)
            else
              for (final (i, r) in list.indexed) ...[
                if (i > 0) const Divider(height: 16),
                Row(
                  key: Key('reports.issue.${r.id}'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 64, child: Text(r.tokenLabel, style: theme.textTheme.titleSmall)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.issueKind(r.kind), style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                          if (r.note != null) Text(r.note!, style: theme.textTheme.bodyMedium),
                          Text(
                            [?r.serviceName, fmt.format(r.createdAt)].join(' · '),
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
          ],
        ),
      ),
    );
  }
}
