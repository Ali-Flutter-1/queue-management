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
import 'setup_form.dart';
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
        onPressed: () => showSetupForm<void>(context, (_) => _WardDialog(branchId: branchId)),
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
    final label = await showSetupForm<String>(
      context,
      (context) => _TextDialog(title: l10n.addBed, subtitle: l10n.bedFormHint(ward.name), label: l10n.bedLabel),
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
    final count = int.tryParse(_count.text);
    final countOk = count != null && count >= 0 && count <= 100;
    final name = _name.text.trim();
    final prefix = _prefix.text.trim().isNotEmpty ? _prefix.text.trim() : (name.isEmpty ? 'W' : name.substring(0, 1).toUpperCase());
    return SetupForm(
      icon: Icons.bed_outlined,
      title: l10n.addWard,
      subtitle: l10n.wardFormHint,
      primaryLabel: l10n.save,
      primaryKey: const Key('ward.save'),
      busy: _busy,
      onPrimary: name.isNotEmpty && countOk ? _save : null,
      children: [
        TextField(
          key: const Key('ward.name'),
          controller: _name,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: l10n.wardNameLabel, hintText: l10n.wardNameHint),
          onChanged: (_) => setState(() {}),
        ),
        FormSection(
          label: l10n.wardTypeLabel,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in WardType.values)
                ChoiceChip(
                  key: Key('ward.type.${t.name}'),
                  label: Text(l10n.wardType(t)),
                  selected: _type == t,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _type = t),
                ),
            ],
          ),
        ),
        FormSection(
          label: l10n.bedsSection,
          helper: l10n.bedPrefixHelp(prefix),
          child: FieldRow(
            children: [
              TextField(
                key: const Key('ward.count'),
                controller: _count,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.bedCountLabel,
                  prefixIcon: const Icon(Icons.bed_outlined),
                  errorText: countOk ? null : l10n.errorInvalidInput,
                ),
                onChanged: (_) => setState(() {}),
              ),
              TextField(
                key: const Key('ward.prefix'),
                controller: _prefix,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(labelText: l10n.bedPrefixLabel, hintText: prefix),
                onChanged: (_) => setState(() {}),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TextDialog extends StatefulWidget {
  const _TextDialog({required this.title, required this.subtitle, required this.label});

  final String title;
  final String subtitle;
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
    return SetupForm(
      icon: Icons.add_box_outlined,
      title: widget.title,
      subtitle: widget.subtitle,
      primaryLabel: l10n.add,
      primaryKey: const Key('textDialog.ok'),
      onPrimary: _c.text.trim().isEmpty ? null : () => Navigator.pop(context, _c.text),
      children: [
        TextField(
          key: const Key('textDialog.field'),
          controller: _c,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(labelText: widget.label),
          onChanged: (_) => setState(() {}),
          onSubmitted: (v) => v.trim().isEmpty ? null : Navigator.pop(context, v),
        ),
      ],
    );
  }
}
