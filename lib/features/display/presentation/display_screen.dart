import '../../../app/error_view.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../app/theme.dart';
import '../../../core/domain/queue_rules.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';
import '../../../core/realtime/live_query.dart';
import '../data/display_providers.dart';
import '../domain/display_repository.dart';

final displayBoardProvider =
    StreamProvider.autoDispose.family<DisplayBoard, ({String branchId, String token})>(
  (ref, args) => liveQuery(
    ref,
    args.branchId,
    () => ref.read(displayRepositoryProvider).displayBoard(args.branchId, args.token),
  ),
);

/// Waiting-room "now serving" screen (FR-17). Meant for a TV or tablet:
/// dark, large type, token numbers only.
class DisplayScreen extends ConsumerWidget {
  const DisplayScreen({super.key, required this.branchId, required this.token});

  final String branchId;
  final String token;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final board = ref.watch(displayBoardProvider((branchId: branchId, token: token)));

    return Theme(
      data: AppTheme.dark(),
      child: Builder(
        builder: (context) => Scaffold(
          body: SafeArea(
            child: board.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => e is AppFailure && e.code == AppErrorCode.forbidden
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(
                          l10n.displayInvalidLink,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                    )
                  : ErrorRetryView(
                      error: e,
                      onRetry: () => ref.invalidate(displayBoardProvider((branchId: branchId, token: token))),
                    ),
              data: (b) => _Board(board: b),
            ),
          ),
        ),
      ),
    );
  }
}

class _Board extends StatelessWidget {
  const _Board({required this.board});

  final DisplayBoard board;

  static const _amber = Color(0xFFF2A33A);
  static const _panel = Color(0xFF2A3445);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final wide = MediaQuery.sizeOf(context).width > 800;
    final big = theme.textTheme.displayLarge?.copyWith(fontWeight: FontWeight.w900, height: 1);

    Widget panel({required Widget child}) => Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(18)),
          child: child,
        );

    final serving = panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            const Icon(Icons.circle, size: 12, color: Color(0xFF7CF0D8)),
            const SizedBox(width: 10),
            Text(l10n.nowServing.toUpperCase(), style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 14),
          if (board.nowServing.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Text(l10n.queueEmptyMessage, style: theme.textTheme.headlineSmall),
            ),
          for (final s in board.nowServing.take(6))
            Container(
              key: Key('display.serving.${s.tokenLabel}'),
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(14),
                border: BorderDirectional(start: BorderSide(color: s.isCalled ? _amber : const Color(0xFF3B82F6), width: 6)),
              ),
              child: Row(
                children: [
                  Text(s.tokenLabel, style: big?.copyWith(color: s.isCalled ? _amber : Colors.white)),
                  const SizedBox(width: 16),
                  const Icon(Icons.arrow_forward, size: 32),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(s.counterName,
                        style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: s.isCalled ? _amber : Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      s.isCalled ? l10n.statusCalled : l10n.statusInService,
                      style: TextStyle(fontWeight: FontWeight.w800, color: s.isCalled ? Colors.black87 : Colors.white),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );

    final side = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                Expanded(child: Text(l10n.upNext.toUpperCase(), style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800))),
                Text(l10n.waitingCount(board.waitingCount), style: theme.textTheme.titleMedium),
              ]),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final (i, t) in board.upNext.indexed)
                    Container(
                      width: 92,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: i == 0 ? const Color(0xFF14695F) : Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(children: [
                        Text(i == 0 ? l10n.nextLabel.toUpperCase() : '#${i + 1}', style: theme.textTheme.labelSmall),
                        Text(t, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                      ]),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Row(children: [
                const Icon(Icons.lock_outline, size: 14),
                const SizedBox(width: 6),
                Expanded(child: Text(l10n.privacyNote, style: theme.textTheme.bodySmall)),
              ]),
            ],
          ),
        ),
        if (board.checkInPayload != null) ...[
          const SizedBox(height: 16),
          panel(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.scanToCheckIn, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      Text(
                        l10n.checkInCodeValue(CheckInPayload.parse(board.checkInPayload!)?.code ?? ''),
                        key: const Key('display.code'),
                        style: theme.textTheme.headlineSmall?.copyWith(color: const Color(0xFF7CF0D8)),
                      ),
                    ],
                  ),
                ),
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(10),
                  child: QrImageView(data: board.checkInPayload!, size: 150),
                ),
              ],
            ),
          ),
        ],
      ],
    );

    return Container(
      color: const Color(0xFF1C2433),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: const Color(0xFF14695F), borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.content_cut, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text('${board.businessName} · ${board.branchName}',
                    style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: board.isOpen ? _amber : Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(board.isOpen ? l10n.liveWaiting(board.waitingCount) : l10n.closedNow,
                    style: TextStyle(fontWeight: FontWeight.w800, color: board.isOpen ? Colors.black87 : Colors.white)),
              ),
              const SizedBox(width: 16),
              const _Clock(),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: SingleChildScrollView(child: serving)),
                      const SizedBox(width: 20),
                      Expanded(flex: 2, child: SingleChildScrollView(child: side)),
                    ],
                  )
                : ListView(children: [serving, const SizedBox(height: 16), side]),
          ),
        ],
      ),
    );
  }
}

class _Clock extends StatefulWidget {
  const _Clock();

  @override
  State<_Clock> createState() => _ClockState();
}

class _ClockState extends State<_Clock> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 20), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Text(formatMinutes(now.hour * 60 + now.minute), style: Theme.of(context).textTheme.headlineMedium);
  }
}
