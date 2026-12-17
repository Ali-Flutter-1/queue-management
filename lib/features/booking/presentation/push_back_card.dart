import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/domain/entities.dart';
import '../../../core/domain/queue_rules.dart';
import '../../../core/domain/ticket_status.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';

/// "Need 5 more minutes" on the app and web ticket. Once per waiting ticket;
/// afterwards it shows until when the customer won't be called.
class PushBackCard extends StatelessWidget {
  const PushBackCard({super.key, required this.ticket, required this.onPushBack, this.busy = false});

  final Ticket ticket;
  final VoidCallback onPushBack;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    if (ticket.status != TicketStatus.waiting) return const SizedBox.shrink();
    final held = ticket.heldUntil;
    if (held != null) {
      return Container(
        key: const Key('ticket.pushedBack'),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: context.tones.infoSoft, borderRadius: BorderRadius.circular(12)),
        child: Row(children: [
          Icon(Icons.more_time, color: context.tones.info),
          const SizedBox(width: 10),
          Expanded(child: Text(l10n.pushedBackUntil(l10n.timeOf(held)), style: theme.textTheme.bodyMedium)),
        ]),
      );
    }
    if (!canPushBack(ticket)) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          key: const Key('ticket.pushBack'),
          icon: const Icon(Icons.more_time),
          label: Text(l10n.needMoreTime(pushbackDuration.inMinutes)),
          onPressed: busy ? null : onPushBack,
        ),
        const SizedBox(height: 4),
        Text(
          l10n.needMoreTimeHelp(pushbackDuration.inMinutes),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}
