import '../../../app/error_view.dart';
import '../../../app/skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/domain/hospital.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';
import '../../../core/utils/run_action.dart';
import '../../beds/data/bed_providers.dart';
import '../../beds/presentation/bed_board_screen.dart';
import '../../../app/theme.dart';
import 'setup_item.dart';

/// FR-19: wards and beds (beds module only). Bed status changes happen on
/// the bed board; here admins add wards and beds.
class WardsTab extends ConsumerWidget {
  const WardsTab({super.key, required this.branchId});

  final String branchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final board = ref.watch(bedBoardProvider(branchId));
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('setup.addWard'),
        icon: const Icon(Icons.add),
        label: Text(l10n.addWard),
        onPressed: () => showDialog<void>(context: context, builder: (_) => _WardDialog(branchId: branchId)),
      ),
      body: board.when(
        loading: () => const LoadingSkeleton(),
        error: (e, _) => ErrorRetryView(error: e, onRetry: () => ref.invalidate(bedBoardProvider(branchId))),
        data: (wards) => wards.isEmpty
            ? Center(child: Text(l10n.noWardsYet))
            : ListView(
                padding: const EdgeInsets.only(bottom: 96),
                children: [
                  for (final w in wards)
                    SetupItem(
                      key: Key('setup.ward.${w.ward.id}'),
                      icon: Icons.bed_outlined,
                      title: w.ward.name,
                      pills: [
                        Pill(label: l10n.wardType(w.ward.type), background: context.tones.infoSoft, foreground: context.tones.info),
                        Pill(icon: Icons.bed_outlined, label: l10n.bedsCount(w.beds.length)),
                      ],
                      detail: w.beds.map((b) => b.bed.label).join(', '),
                      trailing: TextButton.icon(
                        key: Key('setup.addBed.${w.ward.id}'),
                        icon: const Icon(Icons.add),
                        label: Text(l10n.addBed),
                        onPressed: () => _addBed(context, ref, w.ward),
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  Future<void> _addBed(BuildContext context, WidgetRef ref, Ward ward) async {
    final l10n = AppLocalizations.of(context);
    final label = await showDialog<String>(
      context: context,
      builder: (context) => _TextDialog(title: '${l10n.addBed} · ${ward.name}', label: l10n.bedLabel),
    );
    if (label == null || label.trim().isEmpty || !context.mounted) return;
    await runAction(context,
        () => ref.read(bedRepositoryProvider).addBed(wardId: ward.id, label: label, idempotencyKey: const Uuid().v4()));
  }
}

class _WardDialog extends ConsumerStatefulWidget {
  const _WardDialog({required this.branchId});

  final String branchId;

  @override
  ConsumerState<_WardDialog> createState() => _WardDialogState();
}

class _WardDialogState extends ConsumerState<_WardDialog> {
  final _name = TextEditingController();
  final _count = TextEditingController(text: '4');
  final _prefix = TextEditingController();
  WardType _type = WardType.general;
  final _key = const Uuid().v4();
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _count.dispose();
    _prefix.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final count = int.tryParse(_count.text) ?? 0;
    if (_name.text.trim().isEmpty || count < 0 || count > 100) return;
    final prefix = _prefix.text.trim().isEmpty ? _name.text.trim().substring(0, 1).toUpperCase() : _prefix.text.trim();
    setState(() => _busy = true);
    final repo = ref.read(bedRepositoryProvider);
    final ok = await runAction(context, () async {
      final ward = await repo.saveWard(branchId: widget.branchId, name: _name.text, type: _type, idempotencyKey: _key);
      // Keys derived from the dialog key: a retry never adds beds twice.
      for (var i = 1; i <= count; i++) {
        await repo.addBed(wardId: ward.id, label: '$prefix-$i', idempotencyKey: '$_key-bed-$i');
      }
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.addWard),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('ward.name'),
              controller: _name,
              autofocus: true,
              decoration: InputDecoration(labelText: l10n.wardNameLabel),
            ),
            DropdownButtonFormField<WardType>(
              initialValue: _type,
              decoration: InputDecoration(labelText: l10n.counterKindLabel),
              items: [for (final t in WardType.values) DropdownMenuItem(value: t, child: Text(l10n.wardType(t)))],
              onChanged: (t) => setState(() => _type = t!),
            ),
            TextField(
              key: const Key('ward.count'),
              controller: _count,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l10n.bedCountLabel),
            ),
            TextField(
              key: const Key('ward.prefix'),
              controller: _prefix,
              decoration: InputDecoration(labelText: l10n.bedPrefixLabel, hintText: 'W'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(key: const Key('ward.save'), onPressed: _busy ? null : _save, child: Text(l10n.save)),
      ],
    );
  }
}

class _TextDialog extends StatefulWidget {
  const _TextDialog({required this.title, required this.label});

  final String title;
  final String label;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        key: const Key('textDialog.field'),
        controller: _c,
        autofocus: true,
        decoration: InputDecoration(labelText: widget.label),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(
          key: const Key('textDialog.ok'),
          onPressed: () => Navigator.pop(context, _c.text),
          child: Text(l10n.add),
        ),
      ],
    );
  }
}
