import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/language_button.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/config/app_config.dart';
import '../../../core/domain/issue_report.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/utils/clock.dart';
import '../../booking/data/booking_providers.dart';
import '../../booking/domain/ticket_repository.dart';
import '../../profile/presentation/profile_screen.dart' show myHistoryProvider;
import 'report_issue_sheet.dart';

/// Stitch "Customer · Help & Support": searchable FAQ and FR-36 issue reports.
class HelpScreen extends ConsumerStatefulWidget {
  const HelpScreen({super.key});

  @override
  ConsumerState<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends ConsumerState<HelpScreen> {
  String _query = '';

  Future<void> _report() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final now = ref.read(clockProvider)();
    final List<VisitRecord> history;
    try {
      history = await ref.read(myHistoryProvider.future);
    } catch (_) {
      return;
    }
    final active = await ref.read(ticketRepositoryProvider).myActiveTickets();
    if (!mounted) return;
    final fmt = DateFormat.MMMd(Localizations.localeOf(context).toLanguageTag());
    final visits = <ReportableVisit>[
      for (final t in active) (ticketId: t.id, title: t.tokenLabel, subtitle: fmt.format(t.serviceDate)),
      for (final v in history)
        if (now.difference(v.when) <= issueReportWindow)
          (
            ticketId: v.ticket.id,
            title: '${v.businessName} · ${v.branchName}',
            subtitle: '${v.ticket.tokenLabel} · ${v.serviceName} · ${fmt.format(v.when)}',
          ),
    ].take(6).toList();
    if (visits.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.noRecentVisits)));
      return;
    }
    await showReportIssueSheet(
      context,
      visits: visits,
      submit: (id, kind, note, key) =>
          ref.read(ticketRepositoryProvider).reportIssue(id, kind, note: note, idempotencyKey: key),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final faqs = [
      (id: 'turn', q: l10n.faqTurnQ, a: l10n.faqTurnA),
      (id: 'pushBack', q: l10n.faqPushBackQ, a: l10n.faqPushBackA),
      (id: 'missed', q: l10n.faqMissedQ, a: l10n.faqMissedA),
      (id: 'cancel', q: l10n.faqCancelQ, a: l10n.faqCancelA),
      (id: 'wait', q: l10n.faqWaitQ, a: l10n.faqWaitA),
      (id: 'noApp', q: l10n.faqNoAppQ, a: l10n.faqNoAppA),
      (id: 'emergency', q: l10n.faqEmergencyQ, a: l10n.faqEmergencyA),
    ];
    final q = _query.trim().toLowerCase();
    final shown = [
      for (final f in faqs)
        if (q.isEmpty || f.q.toLowerCase().contains(q) || f.a.toLowerCase().contains(q)) f,
    ];

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go(Routes.profile)),
        title: Text(l10n.helpSupport),
        actions: const [LanguageToggle(), SizedBox(width: 12)],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            key: const Key('help.list'),
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                key: const Key('help.search'),
                decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l10n.searchHelpHint),
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: Text(l10n.reportCardTitle, style: theme.textTheme.titleLarge)),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: context.tones.tealSoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(Icons.support_agent, color: context.tones.teal),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(l10n.reportCardBody, style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        key: const Key('help.report'),
                        icon: const Icon(Icons.report_outlined),
                        label: Text(l10n.reportIssue),
                        onPressed: _report,
                      ),
                      const SizedBox(height: 6),
                      Text(l10n.reportIssueHint, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(l10n.faqTitle, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              if (shown.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: Text(l10n.noHelpResults, key: const Key('help.empty'))),
                )
              else
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (final (i, f) in shown.indexed) ...[
                        if (i > 0) const Divider(height: 1),
                        ExpansionTile(
                          key: Key('help.faq.${f.id}'),
                          shape: const Border(),
                          collapsedShape: const Border(),
                          title: Text(f.q, style: theme.textTheme.titleSmall),
                          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          expandedCrossAxisAlignment: CrossAxisAlignment.start,
                          children: [Text(f.a, style: theme.textTheme.bodyMedium)],
                        ),
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    ListTile(
                      key: const Key('help.terms'),
                      title: Text(l10n.termsOfService),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.go(Routes.legal(Routes.terms, from: Routes.help)),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      key: const Key('help.privacy'),
                      title: Text(l10n.privacyPolicy),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.go(Routes.legal(Routes.privacy, from: Routes.help)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.appVersion(l10n.appTitle, AppConfig.version),
                key: const Key('help.version'),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
