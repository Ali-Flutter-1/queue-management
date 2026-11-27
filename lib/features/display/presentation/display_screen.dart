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
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    e is AppFailure && e.code == AppErrorCode.forbidden
                        ? l10n.displayInvalidLink
                        : l10n.errorGeneric,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final wide = MediaQuery.sizeOf(context).width > 800;

    final serving = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.nowServing, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 16),
        if (board.nowServing.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 48),
            child: Text(l10n.queueEmptyMessage, style: theme.textTheme.headlineSmall),
          ),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            for (final s in board.nowServing.take(8))
              Container(
                key: Key('display.serving.${s.tokenLabel}'),
                width: 260,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: s.isCalled ? theme.colorScheme.primary : theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(
                      s.tokenLabel,
                      style: theme.textTheme.displayLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: s.isCalled ? theme.colorScheme.onPrimary : null,
                      ),
                    ),
                    Text(
                      s.counterName,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: s.isCalled ? theme.colorScheme.onPrimary : null,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );

    final side = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.upNext, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final t in board.upNext)
              Chip(label: Text(t, style: theme.textTheme.titleLarge)),
          ],
        ),
        const SizedBox(height: 8),
        Text(l10n.waitingCount(board.waitingCount), style: theme.textTheme.titleMedium),
        if (board.checkInPayload != null) ...[
          const SizedBox(height: 24),
          Text(l10n.scanToCheckIn, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(12),
              child: QrImageView(data: board.checkInPayload!, size: 180),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.checkInCodeValue(CheckInPayload.parse(board.checkInPayload!)?.code ?? ''),
            key: const Key('display.code'),
            style: theme.textTheme.headlineSmall,
          ),
        ],
      ],
    );

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('${board.businessName} · ${board.branchName}',
                    style: theme.textTheme.headlineMedium),
              ),
              if (!board.isOpen)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 16),
                  child: Text(l10n.closedNow, style: theme.textTheme.titleLarge),
                ),
              const _Clock(),
            ],
          ),
          const Divider(height: 32),
          Expanded(
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: SingleChildScrollView(child: serving)),
                      const SizedBox(width: 32),
                      Expanded(flex: 2, child: SingleChildScrollView(child: side)),
                    ],
                  )
                : ListView(children: [serving, const SizedBox(height: 32), side]),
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
