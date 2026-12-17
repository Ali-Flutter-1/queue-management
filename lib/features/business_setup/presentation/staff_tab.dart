import '../../../app/error_view.dart';
import '../../../app/skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/domain/roles.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';
import '../../../core/utils/run_action.dart';
import '../data/business_setup_providers.dart';
import 'business_setup_providers.dart';
import '../../../app/theme.dart';
import 'setup_item.dart';

/// FR-3: invite staff by phone and assign roles. An invite becomes a
/// membership as soon as that phone signs in.
class StaffTab extends ConsumerWidget {
  const StaffTab({super.key, required this.businessId, this.bedsEnabled = false});

  final String businessId;
  final bool bedsEnabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final staff = ref.watch(setupStaffProvider(businessId));

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('setup.invite'),
        icon: const Icon(Icons.person_add_alt),
        label: Text(l10n.inviteStaff),
        onPressed: () async {
          final invited = await showDialog<String>(
            context: context,
            builder: (_) => _InviteDialog(businessId: businessId, bedsEnabled: bedsEnabled),
          );
          if (invited != null && context.mounted) {
            ref.invalidate(setupStaffProvider(businessId));
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.inviteSent(invited))));
          }
        },
      ),
      body: staff.when(
        loading: () => const LoadingSkeleton(),
        error: (e, _) => ErrorRetryView(error: e, onRetry: () => ref.invalidate(setupStaffProvider(businessId))),
        data: (list) => ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            for (final m in list)
              SetupItem(
                key: Key('setup.staff.${m.phone}'),
                icon: m.isPending ? Icons.hourglass_empty : Icons.person_outline,
                muted: m.isPending,
                title: m.name ?? m.phone,
                pills: [
                  Pill(label: l10n.staffRole(m.role), background: context.tones.tealSoft, foreground: context.tones.tealDark),
                  if (m.canManageBeds) Pill(icon: Icons.bed_outlined, label: l10n.canManageBedsLabel),
                  if (m.isPending)
                    Pill(label: l10n.invitePending, background: context.tones.amberSoft, foreground: context.tones.amberInk),
                ],
                detail: m.name != null ? m.phone : null,
                trailing: IconButton(
                  tooltip: l10n.remove,
                  icon: const Icon(Icons.person_remove_outlined),
                  onPressed: () async {
                    final ok = await runAction(
                      context,
                      () => ref.read(businessSetupRepositoryProvider).removeStaff(
                            businessId: businessId,
                            phone: m.phone,
                            idempotencyKey: const Uuid().v4(),
                          ),
                    );
                    if (ok) ref.invalidate(setupStaffProvider(businessId));
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _InviteDialog extends ConsumerStatefulWidget {
  const _InviteDialog({required this.businessId, this.bedsEnabled = false});

  final String businessId;
  final bool bedsEnabled;

  @override
  ConsumerState<_InviteDialog> createState() => _InviteDialogState();
}

class _InviteDialogState extends ConsumerState<_InviteDialog> {
  final _phone = TextEditingController();
  StaffRole _role = StaffRole.staff;
  bool _canManageBeds = false;
  final _key = const Uuid().v4();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(businessSetupRepositoryProvider).inviteStaff(
            businessId: widget.businessId,
            phone: _phone.text.trim(),
            role: _role,
            canManageBeds: _canManageBeds,
            idempotencyKey: _key,
          );
      if (mounted) Navigator.pop(context, _phone.text.trim());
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
      title: Text(l10n.inviteStaff),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const Key('invite.phone'),
            controller: _phone,
            autofocus: true,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: l10n.phoneLabel, hintText: l10n.phoneHint),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<StaffRole>(
            initialValue: _role,
            decoration: InputDecoration(labelText: l10n.roleLabel),
            items: [
              for (final r in StaffRole.values) DropdownMenuItem(value: r, child: Text(l10n.staffRole(r))),
            ],
            onChanged: (r) => setState(() => _role = r!),
          ),
          if (widget.bedsEnabled && _role == StaffRole.staff)
            CheckboxListTile(
              key: const Key('invite.beds'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.canManageBedsLabel),
              value: _canManageBeds,
              onChanged: (v) => setState(() => _canManageBeds = v!),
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
          key: const Key('invite.submit'),
          onPressed: _busy ? null : _submit,
          child: Text(l10n.inviteStaff),
        ),
      ],
    );
  }
}
