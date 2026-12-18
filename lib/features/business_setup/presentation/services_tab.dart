import '../../../app/error_view.dart';
import '../../../app/skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/domain/entities.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/utils/run_action.dart';
import 'setup_form.dart';
import '../../staff_console/presentation/staff_console_providers.dart';
import '../data/business_setup_providers.dart';
import 'business_setup_providers.dart';
import '../../../app/theme.dart';
import 'setup_item.dart';

/// FR-4: services with average duration, price and queue limit.
class ServicesTab extends ConsumerWidget {
  const ServicesTab({super.key, required this.branchId});

  final String branchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final services = ref.watch(setupServicesProvider(branchId));

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('setup.addService'),
        icon: const Icon(Icons.add),
        label: Text(l10n.addService),
        onPressed: () => _edit(context, ref, null),
      ),
      body: services.when(
        loading: () => const LoadingSkeleton(),
        error: (e, _) => ErrorRetryView(error: e, onRetry: () => ref.invalidate(setupServicesProvider(branchId))),
        data: (list) => list.isEmpty
            ? Center(child: Text(l10n.noServicesYet))
            : ListView(
                padding: const EdgeInsets.only(bottom: 96),
                children: [
                  for (final s in list)
                    SetupItem(
                      key: Key('setup.service.${s.id}'),
                      icon: Icons.design_services_outlined,
                      muted: !s.isActive,
                      title: s.name,
                      pills: [
                        Pill(icon: Icons.timer_outlined, label: l10n.minutesValue(s.avgMinutes)),
                        if (s.price != null)
                          Pill(
                            label: l10n.priceLabel(s.price.toString()),
                            background: context.tones.successSoft,
                            foreground: context.tones.success,
                          ),
                        if (!s.isActive)
                          Pill(
                            label: l10n.inactiveLabel,
                            background: context.tones.amberSoft,
                            foreground: context.tones.amberInk,
                          ),
                      ],
                      trailing: const Padding(padding: EdgeInsets.all(8), child: Icon(Icons.edit_outlined, size: 20)),
                      onTap: () => _edit(context, ref, s),
                    ),
                ],
              ),
      ),
    );
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, Service? existing) async {
    final saved = await showSetupForm<bool>(context, (_) => _ServiceDialog(branchId: branchId, existing: existing));
    if (saved == true) {
      ref.invalidate(setupServicesProvider(branchId));
      ref.invalidate(staffServicesProvider(branchId));
    }
  }
}

class _ServiceDialog extends ConsumerStatefulWidget {
  const _ServiceDialog({required this.branchId, this.existing});

  final String branchId;
  final Service? existing;

  @override
  ConsumerState<_ServiceDialog> createState() => _ServiceDialogState();
}

class _ServiceDialogState extends ConsumerState<_ServiceDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _minutes = TextEditingController(text: '${widget.existing?.avgMinutes ?? 15}');
  late final _price = TextEditingController(text: widget.existing?.price?.toString() ?? '');
  late final _maxQueue = TextEditingController(text: widget.existing?.maxQueue?.toString() ?? '');
  late bool _active = widget.existing?.isActive ?? true;
  late bool _appointments = widget.existing?.allowsAppointments ?? false;
  late final _slotMinutes = TextEditingController(text: widget.existing?.slotMinutes?.toString() ?? '');
  late final _slotCapacity = TextEditingController(text: '${widget.existing?.slotCapacity ?? 1}');
  final _key = const Uuid().v4();
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_name, _minutes, _price, _maxQueue, _slotMinutes, _slotCapacity]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final ok = await runAction(context, () async {
      await ref
          .read(businessSetupRepositoryProvider)
          .saveService(
            id: widget.existing?.id,
            branchId: widget.branchId,
            name: _name.text,
            avgMinutes: int.parse(_minutes.text),
            price: _price.text.trim().isEmpty ? null : num.parse(_price.text),
            maxQueue: _maxQueue.text.trim().isEmpty ? null : int.parse(_maxQueue.text),
            isActive: _active,
            allowsAppointments: _appointments,
            slotMinutes: _slotMinutes.text.trim().isEmpty ? null : int.parse(_slotMinutes.text),
            slotCapacity: int.tryParse(_slotCapacity.text) ?? 1,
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
    String? required(String? v) => (v == null || v.trim().isEmpty) ? l10n.requiredField : null;
    String? positiveInt(String? v, {bool optional = false}) {
      if (optional && (v == null || v.trim().isEmpty)) return null;
      final n = int.tryParse(v ?? '');
      return n == null || n < 1 ? l10n.errorInvalidInput : null;
    }

    return SetupForm(
      formKey: _form,
      icon: Icons.content_cut,
      title: widget.existing == null ? l10n.addService : l10n.editService,
      subtitle: l10n.serviceFormHint,
      primaryLabel: l10n.save,
      primaryKey: const Key('service.save'),
      busy: _busy,
      onPrimary: _save,
      children: [
        TextFormField(
          key: const Key('service.name'),
          controller: _name,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l10n.nameLabel, hintText: l10n.serviceNameHint),
          validator: required,
        ),
        TextFormField(
          key: const Key('service.minutes'),
          controller: _minutes,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: l10n.avgMinutesLabel,
            helperText: l10n.avgMinutesHelp,
            prefixIcon: const Icon(Icons.timer_outlined),
            suffixText: l10n.minutesShort,
          ),
          validator: positiveInt,
        ),
        FormSection(
          label: l10n.pricingSection,
          child: FieldRow(
            children: [
              TextFormField(
                controller: _price,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: l10n.priceOptionalLabel, prefixText: '${l10n.currencyShort} '),
                validator: (v) =>
                    v == null || v.trim().isEmpty || (num.tryParse(v) ?? -1) >= 0 ? null : l10n.errorInvalidInput,
              ),
              TextFormField(
                controller: _maxQueue,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l10n.maxQueueShortLabel, helperText: l10n.maxQueueHelp),
                validator: (v) => positiveInt(v, optional: true),
              ),
            ],
          ),
        ),
        ToggleCard(
          key: const Key('service.active'),
          icon: Icons.check_circle_outline,
          title: l10n.activeLabel,
          subtitle: l10n.activeHelp,
          value: _active,
          onChanged: (v) => setState(() => _active = v),
        ),
        ToggleCard(
          key: const Key('service.appointments'),
          icon: Icons.event_available_outlined,
          title: l10n.allowAppointmentsLabel,
          subtitle: l10n.appointmentsHelp,
          value: _appointments,
          onChanged: (v) => setState(() => _appointments = v),
        ),
        if (_appointments)
          FieldRow(
            children: [
              TextFormField(
                key: const Key('service.slotMinutes'),
                controller: _slotMinutes,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.slotMinutesLabel,
                  hintText: _minutes.text,
                  suffixText: l10n.minutesShort,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  final n = int.tryParse(v);
                  return n == null || n < 5 ? l10n.errorInvalidInput : null;
                },
              ),
              TextFormField(
                controller: _slotCapacity,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l10n.slotCapacityLabel),
                validator: positiveInt,
              ),
            ],
          ),
      ],
    );
  }
}
