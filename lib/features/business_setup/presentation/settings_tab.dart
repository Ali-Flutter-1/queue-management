import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../app/routes.dart';
import '../../../core/domain/entities.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/utils/run_action.dart';
import '../../staff_console/presentation/staff_console_providers.dart';
import '../data/business_setup_providers.dart';
import 'business_setup_providers.dart';

final _displayTokenProvider = FutureProvider.autoDispose.family<String, String>(
  (ref, branchId) => ref.watch(businessSetupRepositoryProvider).displayToken(branchId),
);

/// Check-in (FR-15), no-show (FR-16) and waiting-room screen (FR-17) settings.
class SettingsTab extends ConsumerStatefulWidget {
  const SettingsTab({super.key, required this.businessId, required this.branch});

  final String businessId;
  final Branch branch;

  @override
  ConsumerState<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends ConsumerState<SettingsTab> {
  late bool _requireCheckIn = widget.branch.requireCheckIn;
  late int _noShowMinutes = widget.branch.noShowMinutes;
  bool _busy = false;

  static const _minuteOptions = [5, 10, 15, 20, 30, 45, 60];

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    await runAction(
      context,
      () async {
        await ref.read(businessSetupRepositoryProvider).saveBranchSettings(
              widget.branch.id,
              requireCheckIn: _requireCheckIn,
              noShowMinutes: _noShowMinutes,
              idempotencyKey: const Uuid().v4(),
            );
        ref.invalidate(setupBranchProvider(widget.businessId));
        ref.invalidate(myBranchesProvider);
      },
      success: l10n.saved,
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final token = ref.watch(_displayTokenProvider(widget.branch.id)).value;
    final options = {..._minuteOptions, _noShowMinutes}.toList()..sort();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SwitchListTile(
          key: const Key('settings.requireCheckIn'),
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.requireCheckInLabel),
          subtitle: Text(l10n.requireCheckInHelp),
          value: _requireCheckIn,
          onChanged: (v) => setState(() => _requireCheckIn = v),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<int>(
          key: const Key('settings.noShowMinutes'),
          initialValue: _noShowMinutes,
          decoration: InputDecoration(labelText: l10n.noShowMinutesLabel),
          items: [
            for (final m in options) DropdownMenuItem(value: m, child: Text(l10n.minutesValue(m))),
          ],
          onChanged: (m) => setState(() => _noShowMinutes = m!),
        ),
        const SizedBox(height: 16),
        FilledButton(
          key: const Key('settings.save'),
          onPressed: _busy ? null : _save,
          child: Text(l10n.save),
        ),
        const Divider(height: 48),
        Text(l10n.waitingRoomScreenTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(l10n.waitingRoomScreenHelp),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.tonalIcon(
              key: const Key('settings.openDisplay'),
              icon: const Icon(Icons.tv),
              label: Text(l10n.openScreen),
              onPressed: token == null ? null : () => context.go(Routes.display(widget.branch.id, token)),
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.link),
              label: Text(l10n.copyLink),
              onPressed: token == null
                  ? null
                  : () async {
                      final messenger = ScaffoldMessenger.of(context);
                      await Clipboard.setData(ClipboardData(text: Routes.display(widget.branch.id, token)));
                      messenger.showSnackBar(SnackBar(content: Text(l10n.linkCopied)));
                    },
            ),
            TextButton.icon(
              icon: const Icon(Icons.refresh),
              label: Text(l10n.resetLink),
              onPressed: () async {
                final ok = await runAction(
                  context,
                  () => ref
                      .read(businessSetupRepositoryProvider)
                      .rotateDisplayToken(widget.branch.id, idempotencyKey: const Uuid().v4()),
                  success: l10n.resetLinkHelp,
                );
                if (ok) ref.invalidate(_displayTokenProvider(widget.branch.id));
              },
            ),
          ],
        ),
      ],
    );
  }
}
