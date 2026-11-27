import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/entities.dart';
import '../../../core/domain/schedule.dart';
import '../data/business_setup_providers.dart';
import '../domain/business_setup_repository.dart';

/// Phase 1 has one branch per business; multi-branch is phase 4 (FR-24).
final setupBranchProvider = FutureProvider.autoDispose.family<Branch, String>((ref, businessId) async {
  final branches = await ref.watch(businessSetupRepositoryProvider).branchesOf(businessId);
  return branches.first;
});

final setupBusinessProvider = FutureProvider.autoDispose.family<Business, String>((ref, businessId) async {
  final list = await ref.watch(businessSetupRepositoryProvider).myAdminBusinesses();
  return list.firstWhere((b) => b.id == businessId);
});

final setupServicesProvider = FutureProvider.autoDispose.family<List<Service>, String>(
  (ref, branchId) => ref.watch(businessSetupRepositoryProvider).servicesOf(branchId),
);

final setupCountersProvider = FutureProvider.autoDispose.family<List<Counter>, String>(
  (ref, branchId) => ref.watch(businessSetupRepositoryProvider).countersOf(branchId),
);

final setupScheduleProvider = FutureProvider.autoDispose.family<BranchSchedule, String>(
  (ref, branchId) => ref.watch(businessSetupRepositoryProvider).scheduleOf(branchId),
);

final setupStaffProvider = FutureProvider.autoDispose.family<List<StaffMemberView>, String>(
  (ref, businessId) => ref.watch(businessSetupRepositoryProvider).staffOf(businessId),
);
