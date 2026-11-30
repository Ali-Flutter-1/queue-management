import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/domain/entities.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../data/staff_console_providers.dart';
import 'staff_console_providers.dart';

/// Add a walk-in customer (FR-8). Shows the new token on success.
Future<void> showWalkInDialog(BuildContext context, WidgetRef ref, String branchId) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final services = await ref.read(staffServicesProvider(branchId).future);
  final counters = ref.read(staffCountersProvider(branchId)).value ?? const <Counter>[];
  if (!context.mounted || services.isEmpty) return;

  final ticket = await showDialog<Ticket>(
    context: context,
    builder: (_) => _WalkInDialog(branchId: branchId, services: services, counters: counters),
  );
  if (ticket != null) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.walkInAdded(ticket.tokenLabel))));
  }
}

class _WalkInDialog extends ConsumerStatefulWidget {
  const _WalkInDialog({required this.branchId, required this.services, this.counters = const []});

  final String branchId;
  final List<Service> services;

  /// FR-29: staff may put a walk-in in a specific person's line.
  final List<Counter> counters;

  @override
  ConsumerState<_WalkInDialog> createState() => _WalkInDialogState();
}

class _WalkInDialogState extends ConsumerState<_WalkInDialog> {
  final _name = TextEditingController();
  final _phone = TextEditingController();

  /// One key for this dialog: pressing Add again after a failure retries the
  /// same intent instead of creating a second ticket.
  final _key = const Uuid().v4();
  late String _serviceId = widget.services.first.id;
  String? _counterId;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_name.text.trim().isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final ticket = await ref.read(staffQueueRepositoryProvider).addWalkIn(
            branchId: widget.branchId,
            serviceId: _serviceId,
            name: _name.text.trim(),
            phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
            preferredCounterId: _counterId,
            idempotencyKey: _key,
          );
      if (mounted) Navigator.pop(context, ticket);
    } catch (e) {
      if (mounted) setState(() => _error = failureMessage(AppLocalizations.of(context), e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.addWalkIn),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const Key('walkIn.name'),
            controller: _name,
            autofocus: true,
            decoration: InputDecoration(labelText: l10n.nameLabel),
          ),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: l10n.phoneOptionalLabel),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _serviceId,
            decoration: InputDecoration(labelText: l10n.serviceLabel),
            items: [
              for (final s in widget.services) DropdownMenuItem(value: s.id, child: Text(s.name)),
            ],
            onChanged: (id) => setState(() {
              _serviceId = id!;
              _counterId = null;
            }),
          ),
          if (widget.counters.where((c) => c.serviceIds.contains(_serviceId)).length > 1)
            DropdownButtonFormField<String?>(
              key: ValueKey('walkIn.for.$_serviceId'),
              initialValue: _counterId,
              decoration: InputDecoration(labelText: l10n.staffMemberLabel),
              items: [
                DropdownMenuItem(value: null, child: Text(l10n.anyoneOption)),
                for (final c in widget.counters.where((c) => c.serviceIds.contains(_serviceId)))
                  DropdownMenuItem(value: c.id, child: Text(c.name)),
              ],
              onChanged: (id) => setState(() => _counterId = id),
            ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(
          key: const Key('walkIn.submit'),
          onPressed: _busy ? null : _submit,
          child: Text(l10n.add),
        ),
      ],
    );
  }
}
