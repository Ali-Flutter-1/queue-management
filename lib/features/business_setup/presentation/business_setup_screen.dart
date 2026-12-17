import '../../../app/error_view.dart';
import '../../../app/skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/domain/entities.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../staff_console/presentation/staff_shell.dart';
import 'business_setup_providers.dart';
import 'counters_tab.dart';
import 'hours_tab.dart';
import 'services_tab.dart';
import 'settings_tab.dart';
import 'staff_tab.dart';
import 'wards_tab.dart';

/// Business admin setup (FR-3, FR-4, FR-5) inside the business header
/// (Stitch "Business Setup & Settings").
class BusinessSetupScreen extends ConsumerWidget {
  const BusinessSetupScreen({super.key, required this.businessId});

  final String businessId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StaffShell(
      tab: StaffSection.setup,
      businessId: businessId,
      builder: (context, sb) => _SetupBody(businessId: businessId),
    );
  }
}

class _SetupBody extends ConsumerWidget {
  const _SetupBody({required this.businessId});

  final String businessId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final business = ref.watch(setupBusinessProvider(businessId));
    final branch = ref.watch(setupBranchProvider(businessId));
    final error = business.error ?? branch.error;
    if (error != null) {
      return ErrorRetryView(
        error: error,
        onRetry: () => ref
          ..invalidate(setupBusinessProvider(businessId))
          ..invalidate(setupBranchProvider(businessId)),
      );
    }
    if (!business.hasValue || !branch.hasValue) return const LoadingSkeleton();
    final b = business.value!;
    final br = branch.value!;
    final beds = b.has(BusinessModule.beds);

    Tab tab(String key, IconData icon, String text) =>
        Tab(key: Key('setup.tab.$key'), height: 44, child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 18), const SizedBox(width: 6), Text(text)]));

    final tabs = [
      (tab('services', Icons.content_cut, l10n.tabServices), ServicesTab(branchId: br.id)),
      (tab('counters', Icons.chair_alt_outlined, l10n.tabCounters), CountersTab(branchId: br.id)),
      if (beds) (tab('wards', Icons.bed_outlined, l10n.tabWards), WardsTab(branchId: br.id)),
      (tab('hours', Icons.schedule, l10n.tabHours), HoursTab(branchId: br.id)),
      (tab('staff', Icons.groups_outlined, l10n.tabStaff), StaffTab(businessId: b.id, bedsEnabled: beds)),
      (tab('settings', Icons.tune, l10n.tabSettings), SettingsTab(key: ValueKey(br), businessId: b.id, branch: br)),
    ];

    return DefaultTabController(
      length: tabs.length,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: context.tones.tealSoft, borderRadius: BorderRadius.circular(12)),
                  child: Icon(Icons.storefront_outlined, color: theme.colorScheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(l10n.businessSetupTitle, style: theme.textTheme.titleLarge),
                          Pill(
                            dot: true,
                            label: '${b.name} · ${br.name}',
                            background: context.tones.tealSoft,
                            foreground: theme.colorScheme.primary,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              dividerColor: Colors.transparent,
              indicatorSize: TabBarIndicatorSize.tab,
              indicator: BoxDecoration(color: theme.colorScheme.primary, borderRadius: BorderRadius.circular(10)),
              labelColor: theme.colorScheme.onPrimary,
              unselectedLabelColor: theme.colorScheme.onSurface,
              tabs: [for (final t in tabs) t.$1],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListTileTheme(
              data: ListTileThemeData(
                tileColor: theme.colorScheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TabBarView(children: [for (final t in tabs) t.$2]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
