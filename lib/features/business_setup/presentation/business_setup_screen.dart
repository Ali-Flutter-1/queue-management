import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/domain/entities.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import 'business_setup_providers.dart';
import 'counters_tab.dart';
import 'hours_tab.dart';
import 'services_tab.dart';
import 'settings_tab.dart';
import 'staff_tab.dart';
import 'wards_tab.dart';

/// Business admin setup (FR-3, FR-4, FR-5).
class BusinessSetupScreen extends ConsumerWidget {
  const BusinessSetupScreen({super.key, required this.businessId});

  final String businessId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final business = ref.watch(setupBusinessProvider(businessId));
    final branch = ref.watch(setupBranchProvider(businessId));

    final error = business.error ?? branch.error;
    if (error != null) {
      return Scaffold(appBar: AppBar(), body: Center(child: Text(failureMessage(l10n, error))));
    }
    if (!business.hasValue || !branch.hasValue) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final b = business.value!;
    final br = branch.value!;

    final beds = b.has(BusinessModule.beds);
    final tabs = [
      (Tab(key: const Key('setup.tab.services'), text: l10n.tabServices), ServicesTab(branchId: br.id)),
      (Tab(key: const Key('setup.tab.counters'), text: l10n.tabCounters), CountersTab(branchId: br.id)),
      if (beds) (Tab(key: const Key('setup.tab.wards'), text: l10n.tabWards), WardsTab(branchId: br.id)),
      (Tab(key: const Key('setup.tab.hours'), text: l10n.tabHours), HoursTab(branchId: br.id)),
      (Tab(key: const Key('setup.tab.staff'), text: l10n.tabStaff), StaffTab(businessId: b.id, bedsEnabled: beds)),
      (
        Tab(key: const Key('setup.tab.settings'), text: l10n.tabSettings),
        SettingsTab(key: ValueKey(br), businessId: b.id, branch: br),
      ),
    ];

    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: () => context.go(Routes.staff)),
          title: Text('${b.name} · ${br.name}'),
          bottom: TabBar(isScrollable: true, tabs: [for (final t in tabs) t.$1]),
        ),
        body: Column(
          children: [
            if (b.status != BusinessStatus.approved)
              MaterialBanner(
                content: Text(b.status == BusinessStatus.pending
                    ? l10n.businessPendingNotice
                    : l10n.businessSuspendedNotice),
                actions: const [SizedBox.shrink()],
              ),
            Expanded(child: TabBarView(children: [for (final t in tabs) t.$2])),
          ],
        ),
      ),
    );
  }
}
