import 'package:flutter/material.dart';

import '../../../core/domain/reports.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';

/// Chart colours (ADR-036): validated aqua + amber from the reference palette,
/// close to the brand teal/amber, separate light and dark steps. Light-mode
/// contrast < 3:1 is relieved by labels, tooltips and table views. Text never
/// uses series colours.
abstract final class ChartColors {
  static Color series1(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark ? const Color(0xFF00A888) : const Color(0xFF00B894);
  static Color series2(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark ? const Color(0xFFD28E05) : const Color(0xFFF2A600);
}

const _barRadius = Radius.circular(4);

/// One headline number.
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value, this.icon});

  final String label;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(label,
                      style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                ),
                if (icon != null) Icon(icon, size: 18, color: theme.colorScheme.primary),
              ],
            ),
            const SizedBox(height: 4),
            Text(value, style: theme.textTheme.headlineMedium),
          ],
        ),
      ),
    );
  }
}

/// Single-series bar chart of arrivals per hour. Title names the series, so
/// no legend. Hover/long-press a bar for its value; the peak is labelled.
class ArrivalsByHourChart extends StatelessWidget {
  const ArrivalsByHourChart({super.key, required this.report});

  final BranchReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final counts = report.arrivalsByHour;
    // Only show hours that ever have arrivals, padded by one on each side.
    var first = counts.indexWhere((c) => c > 0);
    var last = counts.lastIndexWhere((c) => c > 0);
    if (first < 0) return const SizedBox.shrink();
    first = (first - 1).clamp(0, 23);
    last = (last + 1).clamp(0, 23);
    final max = counts.reduce((a, b) => a > b ? a : b);
    final peak = report.peakHour;
    final muted = theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.arrivalsByHourTitle, style: theme.textTheme.titleMedium),
        if (peak != null)
          Text(l10n.busiestHour(formatMinutes(peak * 60)), style: muted),
        const SizedBox(height: 12),
        SizedBox(
          height: 150,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var h = first; h <= last; h++)
                Expanded(
                  child: Tooltip(
                    message: l10n.arrivalsTooltip(formatMinutes(h * 60), counts[h]),
                    child: Padding(
                      // 2px surface gap between adjacent bars.
                      padding: const EdgeInsets.symmetric(horizontal: 1),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          // Fixed one-line slot so the label never pushes the bar.
                          SizedBox(
                            height: 18,
                            child: h == peak
                                ? FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text('${counts[h]}',
                                        key: const Key('reports.peakLabel'), maxLines: 1, style: muted),
                                  )
                                : null,
                          ),
                          Container(
                            key: Key('reports.hour.$h'),
                            height: max == 0 ? 0 : 130 * counts[h] / max,
                            decoration: BoxDecoration(
                              // The peak hour is emphasised and labelled.
                              color: h == peak ? ChartColors.series2(context) : ChartColors.series1(context),
                              borderRadius: const BorderRadius.vertical(top: _barRadius),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Divider(height: 1, color: theme.colorScheme.outlineVariant),
        const SizedBox(height: 4),
        Row(
          children: [
            for (var h = first; h <= last; h++)
              Expanded(
                child: Text(h % 3 == 0 ? '$h' : '', textAlign: TextAlign.center, maxLines: 1, softWrap: false, overflow: TextOverflow.visible, style: muted),
              ),
          ],
        ),
      ],
    );
  }
}

/// Stacked bars: served (bottom) + no-shows (top) per day, with a legend and
/// a table view toggle.
class DailyChart extends StatefulWidget {
  const DailyChart({super.key, required this.report, required this.now});

  final BranchReport report;
  final DateTime now;

  @override
  State<DailyChart> createState() => _DailyChartState();
}

class _DailyChartState extends State<DailyChart> {
  bool _table = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final days = widget.report.byDay;
    final max = days.fold<int>(0, (m, d) => d.served + d.noShows > m ? d.served + d.noShows : m);
    final muted = theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final labelEvery = days.length <= 7 ? 1 : (days.length / 6).ceil();

    Widget legend(Color c, String label) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 12, height: 12, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2))),
            const SizedBox(width: 6),
            Text(label, style: theme.textTheme.bodySmall),
          ],
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(l10n.dailyTitle, style: theme.textTheme.titleMedium)),
            TextButton(
              key: const Key('reports.dailyToggle'),
              onPressed: () => setState(() => _table = !_table),
              child: Text(_table ? l10n.showChart : l10n.showTable),
            ),
          ],
        ),
        Wrap(spacing: 16, children: [
          legend(ChartColors.series1(context), l10n.legendServed),
          legend(ChartColors.series2(context), l10n.legendNoShows),
        ]),
        const SizedBox(height: 12),
        if (_table)
          DataTable(
            key: const Key('reports.dailyTable'),
            columns: [
              DataColumn(label: Text(l10n.colDay)),
              DataColumn(label: Text(l10n.colServed), numeric: true),
              DataColumn(label: Text(l10n.colNoShows), numeric: true),
            ],
            rows: [
              for (final d in days)
                DataRow(cells: [
                  DataCell(Text(l10n.dayLabel(d.date, widget.now))),
                  DataCell(Text('${d.served}')),
                  DataCell(Text('${d.noShows}')),
                ]),
            ],
          )
        else ...[
          SizedBox(
            height: 160,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final d in days)
                  Expanded(
                    child: Tooltip(
                      message: l10n.dayTooltip(l10n.dayLabel(d.date, widget.now), d.served, d.noShows),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (d.noShows > 0)
                              Container(
                                height: max == 0 ? 0 : 150 * d.noShows / max,
                                decoration: BoxDecoration(
                                  color: ChartColors.series2(context),
                                  borderRadius: const BorderRadius.vertical(top: _barRadius),
                                ),
                              ),
                            // 2px surface gap between stacked segments.
                            if (d.noShows > 0 && d.served > 0) const SizedBox(height: 2),
                            if (d.served > 0)
                              Container(
                                height: max == 0 ? 0 : 150 * d.served / max,
                                decoration: BoxDecoration(
                                  color: ChartColors.series1(context),
                                  borderRadius: d.noShows > 0
                                      ? null
                                      : const BorderRadius.vertical(top: _barRadius),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Divider(height: 1, color: theme.colorScheme.outlineVariant),
          const SizedBox(height: 4),
          Row(
            children: [
              for (var i = 0; i < days.length; i++)
                Expanded(
                  child: Text(i % labelEvery == 0 ? '${days[i].date.day}' : '',
                      textAlign: TextAlign.center, maxLines: 1, softWrap: false, overflow: TextOverflow.visible, style: muted),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
