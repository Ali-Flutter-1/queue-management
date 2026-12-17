import '../../../app/skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../app/theme.dart';
import '../../../core/domain/schedule.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';
import '../../../core/utils/run_action.dart';
import '../data/business_setup_providers.dart';
import 'business_setup_providers.dart';

/// FR-5: weekly hours, breaks and holidays for the branch. Edits stay local
/// until Save; the server validates again.
class HoursTab extends ConsumerWidget {
  const HoursTab({super.key, required this.branchId});

  final String branchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ref
        .watch(setupScheduleProvider(branchId))
        .when(
          loading: () => const LoadingSkeleton(),
          error: (e, _) => Center(child: Text(failureMessage(l10n, e))),
          data: (s) => _HoursEditor(branchId: branchId, initial: s),
        );
  }
}

class _HoursEditor extends ConsumerStatefulWidget {
  const _HoursEditor({required this.branchId, required this.initial});

  final String branchId;
  final BranchSchedule initial;

  @override
  ConsumerState<_HoursEditor> createState() => _HoursEditorState();
}

class _HoursEditorState extends ConsumerState<_HoursEditor> {
  late BranchSchedule _schedule = widget.initial;
  bool _busy = false;

  void _setDay(DayHours d) => setState(
    () => _schedule = _schedule.copyWith(week: [for (final x in _schedule.week) x.weekday == d.weekday ? d : x]),
  );

  Future<int?> _pickTime(int initialMinutes) async {
    final m = initialMinutes.clamp(0, 1439);
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: m ~/ 60, minute: m % 60),
      builder: (context, child) =>
          MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: child!),
    );
    return t == null ? null : t.hour * 60 + t.minute;
  }

  Future<void> _addBreak(DayHours d) async {
    final open = d.open!;
    final start = await _pickTime((open.start + open.end) ~/ 2);
    if (start == null || !mounted) return;
    final end = await _pickTime(start + 30);
    if (end == null) return;
    _setDay(d.copyWith(breaks: [...d.breaks, TimeRange(start, end)]));
  }

  Future<void> _addHoliday() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
    );
    if (date == null) return;
    setState(
      () => _schedule = _schedule.copyWith(
        holidays: [..._schedule.holidays, Holiday(date: date)]..sort((a, b) => a.date.compareTo(b.date)),
      ),
    );
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    await runAction(context, () async {
      await ref
          .read(businessSetupRepositoryProvider)
          .saveSchedule(widget.branchId, _schedule, idempotencyKey: const Uuid().v4());
      ref.invalidate(setupScheduleProvider(widget.branchId));
    }, success: l10n.saved);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final theme = Theme.of(context);
    final problems = _schedule.validate().toSet();
    // 2024-01-01 was a Monday.
    String weekdayName(int weekday) => DateFormat.EEEE(locale).format(DateTime(2024, 1, weekday));

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        for (final d in _schedule.week)
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 6, 8, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(weekdayName(d.weekday), style: theme.textTheme.titleSmall)),
                      if (d.open == null)
                        Pill(label: l10n.dayClosed, background: context.tones.amberSoft, foreground: context.tones.amberInk),
                      Switch(
                        key: Key('hours.day.${d.weekday}'),
                        value: d.open != null,
                        onChanged: (open) =>
                            _setDay(DayHours(weekday: d.weekday, open: open ? const TimeRange(540, 1260) : null)),
                      ),
                    ],
                  ),
                  if (d.open != null)
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        ActionChip(
                          key: Key('hours.open.${d.weekday}'),
                          avatar: const Icon(Icons.wb_sunny_outlined, size: 18),
                          label: Text(formatMinutes(d.open!.start)),
                          onPressed: () async {
                            final m = await _pickTime(d.open!.start);
                            if (m != null) _setDay(d.copyWith(open: () => TimeRange(m, d.open!.end)));
                          },
                        ),
                        const Text('–'),
                        ActionChip(
                          key: Key('hours.close.${d.weekday}'),
                          avatar: const Icon(Icons.nightlight_outlined, size: 18),
                          label: Text(formatMinutes(d.open!.end)),
                          onPressed: () async {
                            final m = await _pickTime(d.open!.end);
                            if (m != null) _setDay(d.copyWith(open: () => TimeRange(d.open!.start, m)));
                          },
                        ),
                        for (final b in d.breaks)
                          InputChip(
                            label: Text(l10n.breakLabel(formatMinutes(b.start), formatMinutes(b.end))),
                            onDeleted: () => _setDay(d.copyWith(breaks: [...d.breaks]..remove(b))),
                          ),
                        ActionChip(
                          avatar: const Icon(Icons.add, size: 18),
                          label: Text(l10n.addBreak),
                          onPressed: () => _addBreak(d),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: Text(l10n.holidaysTitle, style: Theme.of(context).textTheme.titleMedium)),
            TextButton.icon(icon: const Icon(Icons.add), label: Text(l10n.addHoliday), onPressed: _addHoliday),
          ],
        ),
        if (_schedule.holidays.isEmpty) Text(l10n.noHolidays),
        for (final h in _schedule.holidays)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event_busy_outlined),
            title: Text(DateFormat.yMMMMEEEEd(locale).format(h.date)),
            subtitle: h.reason == null ? null : Text(h.reason!),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () =>
                  setState(() => _schedule = _schedule.copyWith(holidays: [..._schedule.holidays]..remove(h))),
            ),
          ),
        const SizedBox(height: 16),
        for (final p in problems)
          Text(l10n.scheduleProblem(p), style: TextStyle(color: Theme.of(context).colorScheme.error)),
        const SizedBox(height: 8),
        FilledButton(
          key: const Key('hours.save'),
          onPressed: _busy || problems.isNotEmpty ? null : _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
