import '../../../app/error_view.dart';
import '../../../app/skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/language_button.dart';
import '../../../app/routes.dart';
import '../../../app/sign_out_button.dart';
import '../../../app/theme.dart';
import '../../../core/domain/entities.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../domain/staff_queue_repository.dart';
import '../../auth/presentation/session_controller.dart';
import 'staff_console_providers.dart';

enum StaffSection { console, beds, reports, setup }

/// Business-side frame from the Stitch designs (ADR-036): brand, branch,
/// optional counter controls, Console / Triage·Beds / Reports / Setup tabs,
/// language and sign-out. Wraps on narrow screens.
class StaffShell extends ConsumerWidget {
  const StaffShell({super.key, required this.tab, required this.builder, this.businessId, this.headerExtras});

  final StaffSection tab;

  /// When opened for a specific business (setup, reports, beds).
  final String? businessId;
  final Widget Function(BuildContext context, StaffBranch current) builder;

  /// Extra header controls (console: counter picker + status).
  final List<Widget> Function(StaffBranch current)? headerExtras;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final branches = ref.watch(myBranchesProvider);
    final selection = ref.watch(staffSelectionProvider);

    return branches.when(
      loading: () => const Scaffold(body: LoadingSkeleton()),
      error: (e, _) => Scaffold(body: ErrorRetryView(error: e, onRetry: () => ref.invalidate(myBranchesProvider))),
      data: (list) {
        if (list.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.staffConsoleTitle), actions: const [LanguageToggle(), SignOutButton()]),
            body: Center(child: Text(l10n.noBranches)),
          );
        }
        final current = list.firstWhere(
          (b) => businessId != null ? b.business.id == businessId : b.branch.id == selection.branchId,
          orElse: () => businessId != null
              ? list.firstWhere((b) => b.business.id == businessId, orElse: () => list.first)
              : list.first,
        );
        return Scaffold(
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Header(tab: tab, current: current, branches: list, extras: headerExtras?.call(current) ?? const []),
                if (current.business.status != BusinessStatus.approved)
                  MaterialBanner(
                    key: const Key('staff.pendingBanner'),
                    backgroundColor: context.tones.amberSoft,
                    content: Text(
                      current.business.status == BusinessStatus.pending
                          ? l10n.businessPendingNotice
                          : l10n.businessSuspendedNotice,
                    ),
                    actions: const [SizedBox.shrink()],
                  ),
                Expanded(child: builder(context, current)),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.tab, required this.current, required this.branches, required this.extras});

  final StaffSection tab;
  final StaffBranch current;
  final List<StaffBranch> branches;
  final List<Widget> extras;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final b = current.business;

    Widget navTab(StaffSection t, String label, String route, Key key) {
      final active = t == tab;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: TextButton(
          key: key,
          style: TextButton.styleFrom(
            backgroundColor: active ? theme.colorScheme.primary : Colors.transparent,
            foregroundColor: active ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface,
            // The current tab is disabled (no-op); keep it readable.
            disabledBackgroundColor: theme.colorScheme.primary,
            disabledForegroundColor: theme.colorScheme.onPrimary,
            padding: EdgeInsets.symmetric(horizontal: MediaQuery.sizeOf(context).width < 600 ? 10 : 14, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: active ? null : () => context.go(route),
          child: Text(label),
        ),
      );
    }

    Widget branchPicker({required bool expand}) => branches.length > 1
        ? DropdownButton<String>(
            value: current.branch.id,
            isDense: true,
            isExpanded: expand,
            underline: const SizedBox(),
            items: [
              for (final x in branches)
                DropdownMenuItem(
                  value: x.branch.id,
                  child: Text('${x.business.name} · ${x.branch.name}', overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (id) {
              ref.read(staffSelectionProvider.notifier).selectBranch(id!);
              // Other tabs are per business; switching goes back to the console.
              if (tab != StaffSection.console) context.go(Routes.staff);
            },
          )
        : Text(
            '${b.name} · ${current.branch.name}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700),
          );

    final sections = Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: SingleChildScrollView(
        // Phones: all four sections don't fit in one line.
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            navTab(StaffSection.console, l10n.tabConsole, Routes.staff, const Key('staff.console')),
            if (b.has(BusinessModule.beds))
              navTab(StaffSection.beds, l10n.tabTriageBeds, Routes.beds(b.id), const Key('staff.beds')),
            if (current.isAdmin)
              navTab(StaffSection.reports, l10n.tabReports, Routes.reports(b.id), const Key('staff.reports')),
            if (current.isAdmin)
              navTab(StaffSection.setup, l10n.tabSetup, Routes.setup(b.id), const Key('staff.setup')),
          ],
        ),
      ),
    );

    // Phones (ADR-036): three thin rows instead of a tall wrapped stack, so
    // the queue starts in the top third of the screen.
    if (MediaQuery.sizeOf(context).width < 600) {
      return Container(
        key: const Key('staff.header.compact'),
        padding: const EdgeInsets.fromLTRB(12, 6, 4, 8),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          border: Border(bottom: BorderSide(color: theme.colorScheme.outlineVariant)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const AppLogo(showName: false),
                const SizedBox(width: 10),
                Expanded(
                  child: DefaultTextStyle.merge(
                    style: const TextStyle(fontWeight: FontWeight.w700),
                    child: branchPicker(expand: true),
                  ),
                ),
                const LanguageToggle(),
                PopupMenuButton<String>(
                  key: const Key('staff.header.menu'),
                  icon: const Icon(Icons.more_vert),
                  onSelected: (v) => v == 'signOut'
                      ? ref.read(sessionControllerProvider.notifier).signOut()
                      : context.go(Routes.customer),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'customer',
                      child: ListTile(leading: const Icon(Icons.storefront_outlined), title: Text(l10n.findPlaceTitle)),
                    ),
                    PopupMenuItem(
                      key: const Key('staff.header.signOut'),
                      value: 'signOut',
                      child: ListTile(leading: const Icon(Icons.logout), title: Text(l10n.signOut)),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Align(alignment: AlignmentDirectional.centerStart, child: sections),
            ),
            if (extras.isNotEmpty) ...[
              const SizedBox(height: 8),
              // One line, no sideways scroll: the last control (the counter
              // status) takes the remaining width so every status stays one
              // tap away instead of being scrolled off screen. With large
              // system text the controls stack instead.
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: MediaQuery.textScalerOf(context).scale(10) > 14
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < extras.length; i++) ...[
                            if (i > 0) const SizedBox(height: 8),
                            i == extras.length - 1
                                ? extras[i]
                                : Align(alignment: AlignmentDirectional.centerStart, child: extras[i]),
                          ],
                        ],
                      )
                    : Row(
                        children: [
                          for (var i = 0; i < extras.length; i++) ...[
                            if (i > 0) const SizedBox(width: 8),
                            i == extras.length - 1 ? Expanded(child: extras[i]) : extras[i],
                          ],
                        ],
                      ),
              ),
            ],
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(bottom: BorderSide(color: theme.colorScheme.outlineVariant)),
      ),
      child: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppLogo(showName: false),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.appTitle, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  Text(
                    l10n.businessTag.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 0.8,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          _BoxedSelect(label: l10n.locationBranch, child: branchPicker(expand: false)),
          ...extras,
          sections,
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const LanguageToggle(),
              IconButton(
                tooltip: l10n.findPlaceTitle,
                icon: const Icon(Icons.storefront_outlined),
                onPressed: () => context.go(Routes.customer),
              ),
              const SignOutButton(),
            ],
          ),
        ],
      ),
    );
  }
}

/// Small labelled box ("Location & branch" over a value).
class _BoxedSelect extends StatelessWidget {
  const _BoxedSelect({required this.label, required this.child, this.tinted = false});

  final String label;
  final Widget child;
  final bool tinted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: tinted ? context.tones.infoSoft : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          DefaultTextStyle.merge(
            style: const TextStyle(fontWeight: FontWeight.w700),
            child: child,
          ),
        ],
      ),
    );
  }
}

/// Public so the console can put its counter picker in the header.
class HeaderBox extends StatelessWidget {
  const HeaderBox({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => _BoxedSelect(label: label, tinted: true, child: child);
}
