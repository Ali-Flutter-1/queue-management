import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../../core/domain/issue_report.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';
import '../../../core/utils/run_action.dart';

/// A visit the customer can report on.
typedef ReportableVisit = ({String ticketId, String title, String subtitle});

/// FR-36 report form, shared by the app (pick a recent visit) and the web
/// ticket (one visit). [submit] is called with one idempotency key per form.
Future<void> showReportIssueSheet(
  BuildContext context, {
  required List<ReportableVisit> visits,
  required Future<void> Function(String ticketId, IssueKind kind, String? note, String idempotencyKey) submit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _ReportIssueForm(visits: visits, submit: submit),
  );
}

class _ReportIssueForm extends StatefulWidget {
  const _ReportIssueForm({required this.visits, required this.submit});

  final List<ReportableVisit> visits;
  final Future<void> Function(String ticketId, IssueKind kind, String? note, String idempotencyKey) submit;

  @override
  State<_ReportIssueForm> createState() => _ReportIssueFormState();
}

class _ReportIssueFormState extends State<_ReportIssueForm> {
  final _note = TextEditingController();
  final _key = const Uuid().v4();
  late String _ticketId = widget.visits.first.ticketId;
  IssueKind? _kind;
  bool _busy = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    final ok = await runAction(
      context,
      () => widget.submit(_ticketId, _kind!, cleanIssueNote(_note.text), _key),
      success: l10n.reportSent,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.reportIssue, style: theme.textTheme.titleLarge),
            if (widget.visits.length > 1) ...[
              const SizedBox(height: 12),
              Text(l10n.reportWhichVisit, style: theme.textTheme.titleSmall),
              for (final v in widget.visits)
                ListTile(
                  key: Key('report.visit.${v.ticketId}'),
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    v.ticketId == _ticketId ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                    color: v.ticketId == _ticketId ? theme.colorScheme.primary : null,
                  ),
                  title: Text(v.title),
                  subtitle: Text(v.subtitle),
                  onTap: () => setState(() => _ticketId = v.ticketId),
                ),
            ],
            const SizedBox(height: 12),
            Text(l10n.reportWhatWrong, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final k in IssueKind.values)
                  ChoiceChip(
                    key: Key('report.kind.${k.name}'),
                    label: Text(l10n.issueKind(k)),
                    selected: _kind == k,
                    showCheckmark: false,
                    labelStyle: TextStyle(color: _kind == k ? Theme.of(context).colorScheme.onPrimary : theme.colorScheme.onSurface),
                    onSelected: (_) => setState(() => _kind = k),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('report.note'),
              controller: _note,
              maxLines: 3,
              maxLength: maxIssueNoteLength,
              decoration: InputDecoration(labelText: l10n.issueNoteLabel, helperText: l10n.issueNoteHint),
            ),
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('report.send'),
              onPressed: _kind == null || _busy ? null : _send,
              child: Text(l10n.sendReport),
            ),
          ],
        ),
      ),
    );
  }
}
