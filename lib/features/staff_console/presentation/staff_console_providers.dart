import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/entities.dart';
import '../../../core/realtime/live_query.dart';
import '../../auth/presentation/session_controller.dart';
import '../data/staff_console_providers.dart';
import '../domain/staff_queue_repository.dart';

final myBranchesProvider = FutureProvider.autoDispose<List<StaffBranch>>((ref) {
  ref.watch(sessionControllerProvider);
  return ref.watch(staffQueueRepositoryProvider).myBranches();
});

/// Which branch and counter this staff member is working at.
class StaffSelection {
  const StaffSelection({this.branchId, this.counterId});

  final String? branchId;
  final String? counterId;
}

final staffSelectionProvider =
    NotifierProvider<StaffSelectionController, StaffSelection>(StaffSelectionController.new);

class StaffSelectionController extends Notifier<StaffSelection> {
  @override
  StaffSelection build() => const StaffSelection();

  void selectBranch(String branchId) => state = StaffSelection(branchId: branchId);

  void selectCounter(String counterId) =>
      state = StaffSelection(branchId: state.branchId, counterId: counterId);
}

final staffBoardProvider = StreamProvider.autoDispose.family<List<BoardEntry>, String>(
  (ref, branchId) =>
      liveQuery(ref, branchId, () => ref.read(staffQueueRepositoryProvider).board(branchId)),
);

final staffCountersProvider = StreamProvider.autoDispose.family<List<Counter>, String>(
  (ref, branchId) =>
      liveQuery(ref, branchId, () => ref.read(staffQueueRepositoryProvider).counters(branchId)),
);

final staffServicesProvider = FutureProvider.autoDispose.family<List<Service>, String>(
  (ref, branchId) => ref.watch(staffQueueRepositoryProvider).services(branchId),
);
