import '../../../app/skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/config/app_config.dart';
import '../../../core/domain/entities.dart';
import '../../../core/domain/geo.dart';
import '../../../core/domain/notifications.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';
import '../../../core/realtime/live_query.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/run_action.dart';
import '../../staff_console/presentation/staff_console_providers.dart';
import '../data/business_setup_providers.dart';
import 'business_setup_providers.dart';
import 'location_pin.dart';

final _displayTokenProvider = FutureProvider.autoDispose.family<String, String>(
  (ref, branchId) => ref.watch(businessSetupRepositoryProvider).displayToken(branchId),
);

/// FR-27: today's messages for the branch, live (a call or a join adds one).
final _messagesTodayProvider = StreamProvider.autoDispose.family<List<OutboundMessage>, String>((ref, branchId) {
  final now = ref.watch(clockProvider)();
  final from = DateTime(now.year, now.month, now.day);
  return liveQuery(ref, branchId,
      () => ref.read(businessSetupRepositoryProvider).messageLog(branchId, from: from, to: from.add(const Duration(days: 1))));
});

/// Settings (Stitch design): queue flow rules (FR-15, FR-16, FR-29), public
/// page (FR-26, FR-35) and waiting-room screen (FR-17). Edits are collected
/// and applied together from the bottom bar.
class SettingsTab extends ConsumerWidget {
  const SettingsTab({super.key, required this.businessId, required this.branch});

  final String businessId;
  final Branch branch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final business = ref.watch(setupBusinessProvider(businessId)).value;
    if (business == null) return const LoadingSkeleton();
    return _SettingsForm(
      key: ValueKey('${business.slug}/${business.listedInDiscovery}/${branch.hashCode}'),
      business: business,
      branch: branch,
    );
  }
}

class _SettingsForm extends ConsumerStatefulWidget {
  const _SettingsForm({super.key, required this.business, required this.branch});

  final Business business;
  final Branch branch;

  @override
  ConsumerState<_SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends ConsumerState<_SettingsForm> {
  late bool _requireCheckIn;
  late int _noShowMinutes;
  late bool _chooseStaff;
  late AssignmentMode _assignment;
  late NotifyChannel _notify;
  late int _nearTurnAt;
  late bool _listed;
  late final TextEditingController _slug;
  late final TextEditingController _address;
  GeoPoint? _pin;
  bool _busy = false;

  static const _minuteOptions = [5, 10, 15, 20, 30, 45, 60];

  @override
  void initState() {
    super.initState();
    _slug = TextEditingController(text: widget.business.slug)..addListener(() => setState(() {}));
    _address = TextEditingController(text: widget.branch.address)..addListener(() => setState(() {}));
    _reset();
  }

  void _reset() {
    _requireCheckIn = widget.branch.requireCheckIn;
    _noShowMinutes = widget.branch.noShowMinutes;
    _chooseStaff = widget.branch.customerChoosesStaff;
    _assignment = widget.branch.assignmentMode;
    _notify = widget.branch.notifyChannel;
    _nearTurnAt = widget.branch.nearTurnAt;
    _listed = widget.business.listedInDiscovery;
    _slug.text = widget.business.slug;
    _address.text = widget.branch.address;
    _pin = _savedPin;
  }

  GeoPoint? get _savedPin {
    final b = widget.branch;
    return b.lat == null || b.lng == null ? null : GeoPoint(b.lat!, b.lng!);
  }

  @override
  void dispose() {
    _slug.dispose();
    _address.dispose();
    super.dispose();
  }

  bool get _branchDirty =>
      _requireCheckIn != widget.branch.requireCheckIn ||
      _noShowMinutes != widget.branch.noShowMinutes ||
      _chooseStaff != widget.branch.customerChoosesStaff ||
      _assignment != widget.branch.assignmentMode ||
      _notify != widget.branch.notifyChannel ||
      _nearTurnAt != widget.branch.nearTurnAt;

  bool get _publicDirty => _listed != widget.business.listedInDiscovery || _slug.text.trim() != widget.business.slug;

  bool get _locationDirty =>
      _address.text.trim() != widget.branch.address || _pin?.lat != _savedPin?.lat || _pin?.lng != _savedPin?.lng;

  bool get _dirty => _branchDirty || _publicDirty || _locationDirty;

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(businessSetupRepositoryProvider);
    setState(() => _busy = true);
    await runAction(
      context,
      () async {
        if (_branchDirty) {
          await repo.saveBranchSettings(
            widget.branch.id,
            requireCheckIn: _requireCheckIn,
            noShowMinutes: _noShowMinutes,
            customerChoosesStaff: _chooseStaff,
            assignmentMode: _assignment,
            notifyChannel: _notify,
            nearTurnAt: _nearTurnAt,
            idempotencyKey: const Uuid().v4(),
          );
        }
        if (_locationDirty) {
          await repo.saveBranchLocation(
            widget.branch.id,
            address: _address.text,
            lat: _pin?.lat,
            lng: _pin?.lng,
            idempotencyKey: const Uuid().v4(),
          );
        }
        if (_publicDirty) {
          await repo.savePublicProfile(
            widget.business.id,
            slug: _slug.text,
            listedInDiscovery: _listed,
            idempotencyKey: const Uuid().v4(),
          );
        }
        ref.invalidate(setupBranchProvider(widget.business.id));
        ref.invalidate(setupBusinessProvider(widget.business.id));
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
    final options = {..._minuteOptions, _noShowMinutes}.toList()..sort();

    final rules = _Section(
      icon: Icons.rule,
      title: l10n.queueFlowRules,
      subtitle: l10n.queueFlowRulesHelp,
      children: [
        _SettingTile(
          child: SwitchListTile(
            key: const Key('settings.requireCheckIn'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.requireCheckInLabel, style: theme.textTheme.titleSmall),
            subtitle: Text(l10n.requireCheckInHelp),
            value: _requireCheckIn,
            onChanged: (v) => setState(() => _requireCheckIn = v),
          ),
        ),
        _SettingTile(
          child: SwitchListTile(
            key: const Key('settings.chooseStaff'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.customerChoosesStaffLabel, style: theme.textTheme.titleSmall),
            subtitle: Text(l10n.customerChoosesStaffHelp),
            value: _chooseStaff,
            onChanged: (v) => setState(() => _chooseStaff = v),
          ),
        ),
        _SettingTile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.assignmentLabel, style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              Text(l10n.assignmentHelp, style: theme.textTheme.bodySmall),
              const SizedBox(height: 10),
              SegmentedButton<AssignmentMode>(
                key: const Key('settings.assignment'),
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  selectedBackgroundColor: theme.colorScheme.primary,
                  selectedForegroundColor: Theme.of(context).colorScheme.onPrimary,
                ),
                segments: [
                  ButtonSegment(
                      value: AssignmentMode.manual, icon: const Icon(Icons.pan_tool_alt_outlined), label: Text(l10n.assignmentManual)),
                  ButtonSegment(value: AssignmentMode.auto, icon: const Icon(Icons.autorenew), label: Text(l10n.assignmentAuto)),
                ],
                selected: {_assignment},
                onSelectionChanged: (s) => setState(() => _assignment = s.single),
              ),
            ],
          ),
        ),
        _SettingTile(
          child: DropdownButtonFormField<int>(
            key: const Key('settings.noShowMinutes'),
            initialValue: _noShowMinutes,
            decoration: InputDecoration(labelText: l10n.noShowMinutesLabel),
            items: [for (final m in options) DropdownMenuItem(value: m, child: Text(l10n.minutesValue(m)))],
            onChanged: (m) => setState(() => _noShowMinutes = m!),
          ),
        ),
      ],
    );

    final public = _PublicPageCard(
      slug: _slug,
      listed: _listed,
      savedSlug: widget.business.slug,
      onListed: (v) => setState(() => _listed = v),
    );
    final display = _DisplayCard(branchId: widget.branch.id);
    final location = _Section(
      icon: Icons.location_on_outlined,
      title: l10n.venueLocation,
      subtitle: l10n.venueLocationHelp,
      children: [
        TextField(
          key: const Key('settings.address'),
          controller: _address,
          decoration: InputDecoration(labelText: l10n.addressLabel),
          maxLines: 2,
        ),
        const SizedBox(height: 12),
        LocationPin(pin: _pin, onChanged: (p) => setState(() => _pin = p)),
      ],
    );
    final messages = _MessagesCard(
      branchId: widget.branch.id,
      channel: _notify,
      nearTurnAt: _nearTurnAt,
      onChannel: (c) => setState(() => _notify = c),
      onNearTurnAt: (v) => setState(() => _nearTurnAt = v),
    );

    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, c) => c.maxWidth >= 900
                ? SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: Column(children: [rules, const SizedBox(height: 16), messages])),
                        const SizedBox(width: 16),
                        Expanded(child: Column(children: [location, const SizedBox(height: 16), public, const SizedBox(height: 16), display])),
                      ],
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [rules, const SizedBox(height: 16), messages, const SizedBox(height: 16), location, const SizedBox(height: 16), public, const SizedBox(height: 16), display],
                  ),
          ),
        ),
        if (_dirty)
          Container(
            key: const Key('settings.saveBar'),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant)),
            ),
            // Wraps on phones: the text above, the buttons below.
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 6,
              children: [
                Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.circle, size: 10, color: context.tones.amber),
                  const SizedBox(width: 8),
                  Text(l10n.unsavedChanges, style: theme.textTheme.titleSmall),
                ]),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  TextButton(
                    key: const Key('settings.discard'),
                    onPressed: _busy ? null : () => setState(_reset),
                    child: Text(l10n.discardChanges),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    key: const Key('settings.save'),
                    icon: const Icon(Icons.save_outlined, size: 18),
                    label: Text(l10n.saveApply),
                    onPressed: _busy ? null : _save,
                  ),
                ]),
              ],
            ),
          ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.icon, required this.title, required this.subtitle, required this.children});

  final IconData icon;
  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(backgroundColor: context.tones.tealSoft, child: Icon(icon, color: theme.colorScheme.primary)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleMedium),
                      Text(subtitle, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: context.tones.infoSoft.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(12),
        ),
        child: child,
      );
}

/// FR-26 / FR-35: link name, search visibility, link and join QR.
class _PublicPageCard extends StatelessWidget {
  const _PublicPageCard({required this.slug, required this.listed, required this.savedSlug, required this.onListed});

  final TextEditingController slug;
  final bool listed;
  final String savedSlug;
  final ValueChanged<bool> onListed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final path = Routes.publicPage(savedSlug);
    final url = AppConfig.absolute(path);
    return _Section(
      icon: Icons.public,
      title: l10n.publicBookingPage,
      subtitle: l10n.publicBookingPageHelp,
      children: [
        TextField(
          key: const Key('settings.slug'),
          controller: slug,
          decoration: InputDecoration(
            labelText: l10n.slugLabel,
            helperText: l10n.slugHelp,
            prefixText: '${Routes.publicPrefix}/',
          ),
        ),
        _SettingTile(
          child: SwitchListTile(
            key: const Key('settings.listed'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.listedInSearchLabel, style: theme.textTheme.titleSmall),
            subtitle: Text(l10n.listedInSearchHelp),
            value: listed,
            onChanged: onListed,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(color: context.tones.tealSoft, borderRadius: BorderRadius.circular(10)),
          child: Row(
            children: [
              Icon(Icons.link, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(child: SelectableText(url, key: const Key('settings.publicUrl'))),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              key: const Key('settings.openPublic'),
              icon: const Icon(Icons.open_in_new, size: 18),
              label: Text(l10n.openPublicPage),
              onPressed: () => context.go(path),
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.copy, size: 18),
              label: Text(l10n.copyLink),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                await Clipboard.setData(ClipboardData(text: url));
                messenger.showSnackBar(SnackBar(content: Text(l10n.linkCopied)));
              },
            ),
          ],
        ),
        if (url.startsWith('http')) ...[
          const SizedBox(height: 16),
          Center(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: context.tones.line),
                  ),
                  child: QrImageView(key: const Key('settings.joinQr'), data: url, size: 170),
                ),
                const SizedBox(height: 6),
                Text(l10n.scanToJoin, style: theme.textTheme.titleSmall),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// FR-17: waiting-room screen link.
class _DisplayCard extends ConsumerWidget {
  const _DisplayCard({required this.branchId});

  final String branchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final token = ref.watch(_displayTokenProvider(branchId)).value;
    final path = token == null ? null : Routes.display(branchId, token);
    return _Section(
      icon: Icons.tv,
      title: l10n.waitingRoomScreenTitle,
      subtitle: l10n.tvDisplayHelp,
      children: [
        if (path != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(color: context.tones.infoSoft, borderRadius: BorderRadius.circular(10)),
            child: Text(AppConfig.absolute(path), maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        const SizedBox(height: 10),
        FilledButton.icon(
          key: const Key('settings.openDisplay'),
          style: FilledButton.styleFrom(
            backgroundColor: context.tones.amber,
            foregroundColor: Colors.black87,
            minimumSize: const Size.fromHeight(48),
          ),
          icon: const Icon(Icons.fullscreen),
          label: Text(l10n.openScreen),
          onPressed: path == null ? null : () => context.go(path),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.copy, size: 18),
                label: Text(l10n.copyLink),
                onPressed: path == null
                    ? null
                    : () async {
                        final messenger = ScaffoldMessenger.of(context);
                        await Clipboard.setData(ClipboardData(text: AppConfig.absolute(path)));
                        messenger.showSnackBar(SnackBar(content: Text(l10n.linkCopied)));
                      },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(l10n.resetLink),
                onPressed: () async {
                  final ok = await runAction(
                    context,
                    () => ref.read(businessSetupRepositoryProvider).rotateDisplayToken(branchId, idempotencyKey: const Uuid().v4()),
                    success: l10n.resetLinkHelp,
                  );
                  if (ok) ref.invalidate(_displayTokenProvider(branchId));
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(l10n.waitingRoomScreenHelp, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

/// FR-27: channel for customers without the app, the "N ahead" point, and
/// today's log. The log shows token numbers and masked phones only.
class _MessagesCard extends ConsumerWidget {
  const _MessagesCard({
    required this.branchId,
    required this.channel,
    required this.nearTurnAt,
    required this.onChannel,
    required this.onNearTurnAt,
  });

  final String branchId;
  final NotifyChannel channel;
  final int nearTurnAt;
  final ValueChanged<NotifyChannel> onChannel;
  final ValueChanged<int> onNearTurnAt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final log = ref.watch(_messagesTodayProvider(branchId)).value ?? const <OutboundMessage>[];
    final byChannel = <MessageChannel, int>{};
    for (final m in log) {
      byChannel[m.channel] = (byChannel[m.channel] ?? 0) + 1;
    }
    final time = DateFormat.Hm(l10n.localeName);

    return _Section(
      icon: Icons.chat_outlined,
      title: l10n.customerMessagesTitle,
      subtitle: l10n.customerMessagesHelp,
      children: [
        _SettingTile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.notifyChannelLabel, style: theme.textTheme.titleSmall),
              const SizedBox(height: 10),
              SegmentedButton<NotifyChannel>(
                key: const Key('settings.notifyChannel'),
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  selectedBackgroundColor: theme.colorScheme.primary,
                  selectedForegroundColor: Theme.of(context).colorScheme.onPrimary,
                ),
                segments: [
                  for (final c in NotifyChannel.values)
                    ButtonSegment(
                      value: c,
                      label: Text(l10n.notifyChannel(c), key: Key('settings.notify.${c.name}')),
                    ),
                ],
                selected: {channel},
                onSelectionChanged: (s) => onChannel(s.single),
              ),
            ],
          ),
        ),
        _SettingTile(
          child: DropdownButtonFormField<int>(
            key: const Key('settings.nearTurnAt'),
            initialValue: nearTurnAt,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.nearTurnLabel),
            items: [
              for (final n in {...nearTurnOptions, nearTurnAt}.toList()..sort())
                DropdownMenuItem(value: n, child: Text('$n')),
            ],
            onChanged: (v) => onNearTurnAt(v!),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(l10n.messagesTodayTitle, style: theme.textTheme.titleSmall),
            for (final e in byChannel.entries)
              Pill(label: '${l10n.messageChannel(e.key)} · ${l10n.messagesSentCount(e.value)}'),
          ],
        ),
        const SizedBox(height: 8),
        if (log.isEmpty)
          Text(l10n.messagesTodayEmpty, key: const Key('settings.messagesEmpty'), style: theme.textTheme.bodySmall)
        else
          for (final m in log.take(8))
            Container(
              key: Key('settings.message.${m.id}'),
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                border: Border.all(color: context.tones.line),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Text(m.tokenLabel, style: theme.textTheme.titleSmall?.copyWith(color: context.tones.tealDark)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          [
                            l10n.messageType(m.type),
                            if (m.type != MessageType.yourTurn && m.type != MessageType.delayed && m.peopleAhead != null) l10n.msgAhead(m.peopleAhead!),
                            if (m.type == MessageType.yourTurn && m.counterName != null) m.counterName!,
                            if (m.estimate != null) l10n.estimate(m.estimate!),
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          [time.format(m.createdAt), if (m.to != null) maskPhone(m.to!)].join(' · '),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Pill(
                    label: l10n.messageChannel(m.channel),
                    background: m.channel == MessageChannel.push ? null : context.tones.successSoft,
                    foreground: m.channel == MessageChannel.push ? null : context.tones.success,
                  ),
                ],
              ),
            ),
      ],
    );
  }
}
