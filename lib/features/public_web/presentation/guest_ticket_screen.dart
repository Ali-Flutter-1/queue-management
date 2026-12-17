import '../../../app/error_view.dart';
import '../../../app/skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../support/presentation/report_issue_sheet.dart';
import '../../../app/language_button.dart';
import '../../../app/theme.dart';
import '../../../core/domain/ticket_status.dart';
import '../../../core/l10n/l10n_labels.dart';
import '../../discovery/presentation/discovery_screen.dart' show TicketSteps;
import '../../../app/routes.dart';
import '../../../core/config/app_config.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/realtime/realtime_providers.dart';
import '../../../core/utils/run_action.dart';
import '../../booking/domain/ticket_repository.dart';
import '../../booking/presentation/ticket_screen.dart';
import '../data/public_providers.dart';
import '../../booking/presentation/push_back_card.dart';

final guestPositionProvider =
    StreamProvider.autoDispose.family<TicketPosition, ({String ticketId, String token})>((ref, a) async* {
  final repo = ref.watch(publicRepositoryProvider);
  final first = await repo.guestPosition(a.ticketId, a.token);
  yield first;
  await for (final _ in ref.watch(realtimeClientProvider).watchBranch(first.ticket.branchId)) {
    try {
      yield await repo.guestPosition(a.ticketId, a.token);
    } catch (_) {
      // Keep last value (NFR-7).
    }
  }
});

/// FR-25: live ticket for a customer without the app or an account.
/// `/t/<ticketId>?k=<secret>`; the link is the key.
class GuestTicketScreen extends ConsumerStatefulWidget {
  const GuestTicketScreen({super.key, required this.ticketId, required this.token});

  final String ticketId;
  final String token;

  @override
  ConsumerState<GuestTicketScreen> createState() => _GuestTicketScreenState();
}

class _GuestTicketScreenState extends ConsumerState<GuestTicketScreen> {
  bool _cancelling = false;
  bool _checkingIn = false;
  String? _cancelKey;
  String? _pushBackKey;
  bool _pushingBack = false;

  Future<void> _pushBack() async {
    _pushBackKey ??= const Uuid().v4();
    setState(() => _pushingBack = true);
    await runAction(context, () => ref.read(publicRepositoryProvider)
        .guestPushBack(widget.ticketId, widget.token, idempotencyKey: _pushBackKey!));
    if (mounted) setState(() => _pushingBack = false);
  }

  Future<void> _leave({required bool isAppointment}) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.leaveQueueConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.stay)),
          FilledButton(
            key: const Key('ticket.leave.confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.leave),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    _cancelKey ??= const Uuid().v4();
    setState(() => _cancelling = true);
    await runAction(context, () => ref.read(publicRepositoryProvider)
        .guestCancel(widget.ticketId, widget.token, idempotencyKey: _cancelKey!));
    if (mounted) setState(() => _cancelling = false);
  }

  Future<void> _enterCode() async {
    final l10n = AppLocalizations.of(context);
    final code = await showDialog<String>(context: context, builder: (_) => const CheckInCodeDialog());
    if (code == null || code.trim().isEmpty || !mounted) return;
    setState(() => _checkingIn = true);
    await runAction(
      context,
      () => ref.read(publicRepositoryProvider)
          .guestCheckIn(widget.ticketId, widget.token, code, idempotencyKey: const Uuid().v4()),
      success: l10n.checkedIn,
    );
    if (mounted) setState(() => _checkingIn = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final position = ref.watch(guestPositionProvider((ticketId: widget.ticketId, token: widget.token)));
    final link = AppConfig.absolute(Routes.guestTicket(widget.ticketId, widget.token));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.ticketTitle), actions: const [LanguageToggle(), SizedBox(width: 8)]),
      body: position.when(
        loading: () => const LoadingSkeleton(),
        error: (e, _) => e is AppFailure && e.code == AppErrorCode.forbidden
            ? Center(child: Text(l10n.ticketLinkInvalid))
            : ErrorRetryView(
                error: e,
                onRetry: () => ref.invalidate(guestPositionProvider((ticketId: widget.ticketId, token: widget.token))),
              ),
        data: (p) => _GuestBody(
          position: p,
          link: link,
          cancelling: _cancelling,
          checkingIn: _checkingIn,
          onLeave: () => _leave(isAppointment: false),
          onEnterCode: _enterCode,
          onPushBack: _pushBack,
          pushingBack: _pushingBack,
          onReport: () => showReportIssueSheet(
            context,
            visits: [(ticketId: widget.ticketId, title: p.ticket.tokenLabel, subtitle: p.serviceName ?? '')],
            submit: (id, kind, note, key) => ref
                .read(publicRepositoryProvider)
                .guestReportIssue(id, widget.token, kind, note: note, idempotencyKey: key),
          ),
        ),
      ),
    );
  }
}

/// Guest live ticket (Stitch "Guest Registration" design).
class _GuestBody extends StatelessWidget {
  const _GuestBody({
    required this.position,
    required this.link,
    required this.cancelling,
    required this.checkingIn,
    required this.onLeave,
    required this.onEnterCode,
    required this.onReport,
    required this.onPushBack,
    required this.pushingBack,
  });

  final TicketPosition position;
  final String link;
  final bool cancelling;
  final bool checkingIn;
  final VoidCallback onLeave;
  final VoidCallback onEnterCode;
  final VoidCallback onReport;
  final VoidCallback onPushBack;
  final bool pushingBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final t = position.ticket;
    final step = switch (t.status) {
      TicketStatus.waiting => 2,
      TicketStatus.called => 3,
      TicketStatus.inService || TicketStatus.completed => 4,
      _ => 1,
    };
    final called = t.status == TicketStatus.called;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
              decoration: BoxDecoration(color: context.tones.infoSoft, borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  const Icon(Icons.bookmark_border, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(l10n.webTicketActive, style: theme.textTheme.bodySmall)),
                  TextButton.icon(
                    key: const Key('guest.copyLink'),
                    icon: const Icon(Icons.share_outlined, size: 16),
                    label: Text(l10n.saveLink),
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      await Clipboard.setData(ClipboardData(text: link));
                      messenger.showSnackBar(SnackBar(content: Text(l10n.linkCopied)));
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(height: 5, color: called ? context.tones.amber : theme.colorScheme.primary),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(t.walkInName ?? '', style: theme.textTheme.titleLarge)),
                            Pill(icon: Icons.sync, label: l10n.liveStatus),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          decoration: BoxDecoration(
                            color: called ? context.tones.amberSoft : context.tones.infoSoft.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            children: [
                              Text(l10n.yourTokenNumber.toUpperCase(), style: theme.textTheme.labelMedium),
                              Text(t.tokenLabel,
                                  style: theme.textTheme.displayMedium?.copyWith(color: context.tones.tealDark)),
                              const SizedBox(height: 6),
                              Pill(
                                dot: true,
                                label: t.status == TicketStatus.waiting
                                    ? l10n.peopleAhead(position.peopleAhead)
                                    : l10n.ticketStatus(t.status),
                                background: context.tones.amberSoft,
                                foreground: context.tones.amberInk,
                              ),
                              if (called && position.counterName != null) ...[
                                const SizedBox(height: 8),
                                Text(l10n.goToCounter(position.counterName!), style: theme.textTheme.titleMedium),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _InfoTile(
                                label: l10n.estWaitShort,
                                value: t.status == TicketStatus.waiting ? l10n.estimate(position.estimate) : '—',
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _InfoTile(
                                label: l10n.serviceShort,
                                value: position.serviceName ?? '',
                                sub: position.preferredCounterName ?? l10n.anyAvailable,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Card(child: Padding(padding: const EdgeInsets.all(16), child: TicketSteps(current: step))),
            if (position.requiresCheckIn)
              Card(
                color: context.tones.amberSoft,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(children: [
                        const Icon(Icons.qr_code_2),
                        const SizedBox(width: 8),
                        Expanded(child: Text(l10n.checkInTitle, style: theme.textTheme.titleMedium)),
                      ]),
                      const SizedBox(height: 4),
                      Text(l10n.checkInHelp, style: theme.textTheme.bodySmall),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        key: const Key('ticket.enterCode'),
                        onPressed: checkingIn ? null : onEnterCode,
                        child: Text(l10n.enterCode),
                      ),
                    ],
                  ),
                ),
              ),
            if (t.status == TicketStatus.waiting) ...[
              const SizedBox(height: 8),
              PushBackCard(ticket: t, onPushBack: onPushBack, busy: pushingBack),
            ],
            const SizedBox(height: 8),
            if (t.status == TicketStatus.waiting)
              OutlinedButton.icon(
                key: const Key('ticket.leave'),
                style: OutlinedButton.styleFrom(foregroundColor: theme.colorScheme.error),
                icon: const Icon(Icons.cancel_outlined),
                label: Text(l10n.leaveQueue),
                onPressed: cancelling ? null : onLeave,
              ),
            const SizedBox(height: 4),
            TextButton.icon(
              key: const Key('guest.report'),
              icon: const Icon(Icons.report_outlined, size: 18),
              label: Text(l10n.reportProblem),
              onPressed: onReport,
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.label, required this.value, this.sub});

  final String label;
  final String value;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.bodySmall),
          Text(value, style: theme.textTheme.titleMedium),
          if (sub != null) Text(sub!, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

