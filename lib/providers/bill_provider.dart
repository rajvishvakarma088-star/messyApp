import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/bill_service.dart';
import '../models/bill_model.dart';
import '../core/utils/date_utils.dart';
import '../core/utils/bill_calculator.dart';
import 'auth_provider.dart';
import 'mess_provider.dart';
import 'leave_provider.dart';
import 'attendance_provider.dart';
import '../models/attendance_record_model.dart';

final billServiceProvider = Provider<BillService>((ref) {
  return BillService();
});

final selectedBillMonthProvider = StateProvider<String>((ref) {
  return AppDateUtils.formatMonthForDb(DateTime.now());
});

// Stored bill stream for member
final myBillProvider = StreamProvider<BillModel?>((ref) {
  final userProfile = ref.watch(userProfileProvider).value;
  if (userProfile == null || userProfile.messId.isEmpty) return Stream.value(null);
  
  final selectedMonth = ref.watch(selectedBillMonthProvider);
  return ref.watch(billServiceProvider).streamMemberBill(userProfile.messId, userProfile.uid, selectedMonth);
});

// Stored bills stream for owner
final allBillsForMonthProvider = StreamProvider<List<BillModel>>((ref) {
  final userProfile = ref.watch(userProfileProvider).value;
  if (userProfile == null || userProfile.messId.isEmpty) return Stream.value([]);
  
  final selectedMonth = ref.watch(selectedBillMonthProvider);
  return ref.watch(billServiceProvider).streamAllBillsForMonth(userProfile.messId, selectedMonth);
});

// Live recalculation provider (combines streams to calculate monthly bill live)
final liveMonthlyBillProvider = FutureProvider<BillModel?>((ref) async {
  final mess = ref.watch(currentMessProvider).value;
  final member = ref.watch(currentMemberProvider).value;
  final leaves = ref.watch(myLeavesProvider).value ?? [];
  final selectedMonth = ref.watch(selectedBillMonthProvider);

  if (mess == null || member == null) return null;

  // Fetch month's attendance records
  final attendanceService = ref.watch(attendanceServiceProvider);
  final attendanceMap = await attendanceService.getMemberMonthAttendance(
    mess.id,
    member.id,
    selectedMonth,
  );
  
  final records = attendanceMap.values.toList();
  final approvedLeaves = leaves.where((l) => l.status == 'approved').toList();

  return BillCalculator.calculateBill(
    records: records,
    approvedLeaves: approvedLeaves,
    mess: mess,
    memberId: member.id,
    memberName: member.name,
    memberPlan: member.plan,
    month: selectedMonth,
  );
});
