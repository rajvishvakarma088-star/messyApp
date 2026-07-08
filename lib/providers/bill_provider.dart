import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/bill_service.dart';
import '../models/bill_model.dart';
import '../core/utils/date_utils.dart';
import '../core/utils/bill_calculator.dart';
import 'auth_provider.dart';
import 'mess_provider.dart';
import 'leave_provider.dart';
import 'attendance_provider.dart';

final billServiceProvider = Provider<BillService>((ref) {
  return BillService();
});

final selectedBillMonthProvider = StateProvider<String>((ref) {
  return AppDateUtils.formatMonthForDb(DateTime.now());
});

// Stored bill stream for member
final myBillProvider = StreamProvider<BillModel?>((ref) {
  final userProfile = ref.watch(userProfileProvider).value;
  final member = ref.watch(currentMemberProvider).value;
  if (userProfile == null || userProfile.messId.isEmpty || member == null) {
    return Stream.value(null);
  }

  final selectedMonth = ref.watch(selectedBillMonthProvider);
  return ref
      .watch(billServiceProvider)
      .streamMemberBill(userProfile.messId, member.id, selectedMonth);
});

// Stored bills stream for owner
final allBillsForMonthProvider = StreamProvider<List<BillModel>>((ref) {
  final userProfile = ref.watch(userProfileProvider).value;
  if (userProfile == null || userProfile.messId.isEmpty) {
    return Stream.value([]);
  }

  final selectedMonth = ref.watch(selectedBillMonthProvider);
  return ref
      .watch(billServiceProvider)
      .streamAllBillsForMonth(userProfile.messId, selectedMonth);
});

// Live recalculation provider (combines streams to calculate monthly bill live)
final liveMonthlyBillProvider = FutureProvider<BillModel?>((ref) async {
  final mess = ref.watch(currentMessProvider).value;
  final member = ref.watch(currentMemberProvider).value;
  final leaves = ref.watch(myLeavesProvider).value ?? [];
  final storedBill = ref.watch(myBillProvider).value;
  final selectedMonth = ref.watch(selectedBillMonthProvider);
  final attendanceAsync = ref.watch(memberMonthAttendanceProvider(selectedMonth));

  if (mess == null || member == null) return null;

  if (storedBill != null) return storedBill;

  final attendanceMap = attendanceAsync.value;
  if (attendanceMap == null) return null;

  final records = attendanceMap.values.toList();
  final approvedLeaves = leaves.where((l) => l.status == 'approved').toList();

  final calculatedBill = BillCalculator.calculateBill(
    records: records,
    approvedLeaves: approvedLeaves,
    mess: mess,
    memberId: member.id,
    memberName: member.name,
    memberPlan: member.plan,
    month: selectedMonth,
  );

  return calculatedBill;
});

final pendingVerificationBillsProvider = Provider<List<BillModel>>((ref) {
  final allBills = ref.watch(allBillsForMonthProvider).value ?? [];
  return allBills.where((bill) => bill.status == 'pending_verification').toList();
});
