import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/leave_service.dart';
import '../models/leave_model.dart';
import 'auth_provider.dart';

final leaveServiceProvider = Provider<LeaveService>((ref) {
  return LeaveService();
});

final myLeavesProvider = StreamProvider<List<LeaveModel>>((ref) {
  final userProfile = ref.watch(userProfileProvider).value;
  final member = ref.watch(currentMemberProvider).value;
  if (userProfile == null || userProfile.messId.isEmpty || member == null) {
    return Stream.value([]);
  }

  return ref
      .watch(leaveServiceProvider)
      .streamMemberLeaves(userProfile.messId, member.id);
});

final pendingLeavesProvider = StreamProvider<List<LeaveModel>>((ref) {
  final userProfile = ref.watch(userProfileProvider).value;
  if (userProfile == null || userProfile.messId.isEmpty) {
    return Stream.value([]);
  }

  return ref
      .watch(leaveServiceProvider)
      .streamAllPendingLeaves(userProfile.messId);
});

final allLeavesProvider = StreamProvider<List<LeaveModel>>((ref) {
  final userProfile = ref.watch(userProfileProvider).value;
  if (userProfile == null || userProfile.messId.isEmpty) {
    return Stream.value([]);
  }

  return ref.watch(leaveServiceProvider).streamAllLeaves(userProfile.messId);
});
