import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/reports.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/file_share.dart';
import '../../../core/utils/run_action.dart';
import 'report_export.dart';

enum _Format { csv, pdf }

/// "Export" menu on the reports screen (FR-22): CSV or PDF of the report on
/// screen. Disabled until the report has loaded.
class ReportExportButton extends ConsumerStatefulWidget {
  const ReportExportButton({super.key, required this.report, required this.businessName, required this.branchName});

  final BranchReport? report;
  final String businessName;
  final String branchName;

  @override
  ConsumerState<ReportExportButton> createState() => _ReportExportButtonState();
}

class _ReportExportButtonState extends ConsumerState<ReportExportButton> {
  bool _busy = false;

  Future<void> _export(_Format format) async {
    final report = widget.report;
    if (report == null) return;
    final l10n = AppLocalizations.of(context);
    final share = ref.read(fileSharerProvider);
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
    final export = ReportExport(
      l10n,
      report,
      businessName: widget.businessName,
      branchName: widget.branchName,
      now: ref.read(clockProvider)(),
    );
    setState(() => _busy = true);
    await runAction(context, () async {
      switch (format) {
        case _Format.csv:
          await share(export.csvBytes(), name: export.fileName('csv'), mimeType: 'text/csv', origin: origin);
        case _Format.pdf:
          await share(await export.pdfBytes(), name: export.fileName('pdf'), mimeType: 'application/pdf', origin: origin);
      }
    });
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final enabled = widget.report != null && !_busy;
    return MenuAnchor(
      menuChildren: [
        MenuItemButton(
          key: const Key('reports.export.csv'),
          leadingIcon: const Icon(Icons.table_view_outlined),
          onPressed: () => _export(_Format.csv),
          child: _MenuLabel(title: l10n.exportCsv, hint: l10n.exportCsvHint),
        ),
        MenuItemButton(
          key: const Key('reports.export.pdf'),
          leadingIcon: const Icon(Icons.picture_as_pdf_outlined),
          onPressed: () => _export(_Format.pdf),
          child: _MenuLabel(title: l10n.exportPdf, hint: l10n.exportPdfHint),
        ),
      ],
      builder: (context, controller, _) => OutlinedButton.icon(
        key: const Key('reports.export'),
        icon: _busy
            ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.ios_share, size: 18),
        label: Text(l10n.exportReport),
        onPressed: enabled ? () => controller.isOpen ? controller.close() : controller.open() : null,
      ),
    );
  }
}

class _MenuLabel extends StatelessWidget {
  const _MenuLabel({required this.title, required this.hint});

  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title),
        Text(hint, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ],
    );
  }
}
