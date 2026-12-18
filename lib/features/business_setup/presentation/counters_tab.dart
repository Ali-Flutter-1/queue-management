import '../../../app/error_view.dart';
import '../../../app/skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/domain/entities.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';
import '../../../core/utils/run_action.dart';
import 'setup_form.dart';
import '../data/business_setup_providers.dart';
import 'business_setup_providers.dart';
import '../../../app/theme.dart';
import 'setup_item.dart';

/// FR-4: counters / providers (desk, chair, doctor, room) and the services
/// each one serves. Opening/closing a counter happens in the staff console.
class CountersTab extends ConsumerWidget {
  const CountersTab({super.key, required this.branchId});

  final String branchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final counters = ref.watch(setupCountersProvider(branchId));
    final services = ref.watch(setupServicesProvider(branchId)).value ?? const <Service>[];
    final names = {for (final s in services) s.id: s.name};

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('setup.addCounter'),
        icon: const Icon(Icons.add),
        label: Text(l10n.addCounter),
        onPressed: () => _edit(context, ref, services, null),
      ),
      body: counters.when(
        loading: () => const LoadingSkeleton(),
        error: (e, _) => ErrorRetryView(error: e, onRetry: () => ref.invalidate(setupCountersProvider(branchId))),
        data: (list) => list.isEmpty
            ? Center(child: Text(l10n.noCountersYet))
            : ListView(
                padding: const EdgeInsets.only(bottom: 96),
                children: [
                  for (final c in list)
                    SetupItem(
                      key: Key('setup.counter.${c.id}'),
                      icon: Icons.chair_alt_outlined,
                      title: c.name,
                      pills: [Pill(label: l10n.counterKind(c.kind), background: context.tones.infoSoft, foreground: context.tones.info)],
                      detail: c.serviceIds.map((id) => names[id] ?? '').join(', '),
                      trailing: const Padding(padding: EdgeInsets.all(8), child: Icon(Icons.edit_outlined, size: 20)),
                      onTap: () => _edit(context, ref, services, c),
                    ),
                ],
              ),
      ),
    );
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, List<Service> services, Counter? existing) async {
    final l10n = AppLocalizations.of(context);
    if (services.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.addServiceFirst)));
      return;
    }
    final saved = await showSetupForm<bool>(
      context,
      (_) => _CounterDialog(branchId: branchId, services: services, existing: existing),
    );
    if (saved == true) ref.invalidate(setupCountersProvider(branchId));
  }
}

class _CounterDialog extends ConsumerStatefulWidget {
  const _CounterDialog({required this.branchId, required this.services, this.existing});

  final String branchId;
  final List<Service> services;
  final Counter? existing;

  @override
  ConsumerState<_CounterDialog> createState() => _CounterDialogState();
}

class _CounterDialogState extends ConsumerState<_CounterDialog> {
  late final _name = TextEditingController(text: widget.existing?.name);
  late CounterKind _kind = widget.existing?.kind ?? CounterKind.desk;
  late final Set<String> _serviceIds = {...?widget.existing?.serviceIds};
  final _key = const Uuid().v4();
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final ok = await runAction(context, () async {
      await ref.read(businessSetupRepositoryProvider).saveCounter(
            id: widget.existing?.id,
            branchId: widget.branchId,
            name: _name.text,
            kind: _kind,
            serviceIds: _serviceIds,
            idempotencyKey: _key,
          );
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canSave = !_busy && _name.text.trim().isNotEmpty && _serviceIds.isNotEmpty;
    return SetupForm(
      icon: Icons.chair_alt_outlined,
      title: widget.existing == null ? l10n.addCounter : l10n.editCounter,
      subtitle: l10n.counterFormHint,
      primaryLabel: l10n.save,
      primaryKey: const Key('counter.save'),
      busy: _busy,
      onPrimary: canSave ? _save : null,
      children: [
        TextField(
          key: const Key('counter.name'),
          controller: _name,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: l10n.nameLabel, hintText: l10n.counterNameHint),
          onChanged: (_) => setState(() {}),
        ),
        FormSection(
          label: l10n.counterKindLabel,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final k in CounterKind.values)
                ChoiceChip(
                  key: Key('counter.kind.${k.name}'),
                  avatar: Icon(_kindIcon(k), size: 18),
                  label: Text(l10n.counterKind(k)),
                  selected: _kind == k,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _kind = k),
                ),
            ],
          ),
        ),
        FormSection(
          label: l10n.servicesServedLabel,
          helper: l10n.counterServicesHelp,
          child: Wrap(
            key: const Key('counter.services'),
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in widget.services)
                FilterChip(
                  key: Key('counter.service.${s.id}'),
                  label: Text(s.name),
                  selected: _serviceIds.contains(s.id),
                  onSelected: (v) => setState(() => v ? _serviceIds.add(s.id) : _serviceIds.remove(s.id)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

IconData _kindIcon(CounterKind k) => switch (k) {
      CounterKind.desk => Icons.desk_outlined,
      CounterKind.chair => Icons.chair_alt_outlined,
      CounterKind.doctor => Icons.medical_services_outlined,
      CounterKind.room => Icons.meeting_room_outlined,
    };
