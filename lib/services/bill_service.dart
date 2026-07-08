import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/bill_model.dart';
import '../models/mess_model.dart';
import '../models/member_model.dart';
import '../models/leave_model.dart';
import '../core/utils/bill_calculator.dart';
import 'attendance_service.dart';

class BillService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final AttendanceService _attendanceService = AttendanceService();

  Future<BillModel?> generateBill(
    String messId,
    String memberId,
    String month,
  ) async {
    // 1. Fetch Mess Model
    final messDoc = await _db.collection('messes').doc(messId).get();
    if (!messDoc.exists || messDoc.data() == null) return null;
    final mess = MessModel.fromJson(messDoc.data()!, messDoc.id);

    // 2. Fetch Member Model
    final memberDoc = await _db
        .collection('messes')
        .doc(messId)
        .collection('members')
        .doc(memberId)
        .get();
    if (!memberDoc.exists || memberDoc.data() == null) return null;
    final member = MemberModel.fromJson(memberDoc.data()!, memberDoc.id);

    // 3. Fetch Month Attendance Records
    final attendanceMap = await _attendanceService.getMemberMonthAttendance(
      messId,
      memberId,
      month,
    );
    final records = attendanceMap.values.toList();

    // 4. Fetch Month Approved Leaves
    final leavesSnap = await _db
        .collection('messes')
        .doc(messId)
        .collection('leaves')
        .where('memberId', isEqualTo: memberId)
        .where('status', isEqualTo: 'approved')
        .get();

    final approvedLeaves = leavesSnap.docs
        .map((doc) => LeaveModel.fromJson(doc.data(), doc.id))
        .toList();

    // 5. Calculate bill details
    final calculatedBill = BillCalculator.calculateBill(
      records: records,
      approvedLeaves: approvedLeaves,
      mess: mess,
      memberId: memberId,
      memberName: member.name,
      memberPlan: member.plan,
      month: month,
    );

    // 6. Preserve paid status when regeneration does not change the amount.
    final billRef = _db
        .collection('messes')
        .doc(messId)
        .collection('bills')
        .doc(month)
        .collection('records')
        .doc(memberId);

    final existingSnap = await billRef.get();
    BillModel billToWrite = calculatedBill;

    if (existingSnap.exists && existingSnap.data() != null) {
      final existing = BillModel.fromJson(
        existingSnap.data()!,
        existingSnap.id,
      );
      final amountUnchanged =
          (existing.totalAmount - calculatedBill.totalAmount).abs() < 0.01;

      if (existing.status == 'paid' && amountUnchanged) {
        billToWrite = calculatedBill.copyWith(
          status: existing.status,
          paidAt: existing.paidAt,
          paymentMethod: existing.paymentMethod,
        );
      }
    }

    await billRef.set(billToWrite.toJson());
    return billToWrite;
  }

  Future<void> markBillPaid(
    String messId,
    String memberId,
    String month,
    String paymentMethod,
  ) async {
    const allowedMethods = {'upi', 'cash', 'online'};
    if (!allowedMethods.contains(paymentMethod)) {
      throw ArgumentError.value(
        paymentMethod,
        'paymentMethod',
        'Use upi, cash, or online',
      );
    }

    await _db
        .collection('messes')
        .doc(messId)
        .collection('bills')
        .doc(month)
        .collection('records')
        .doc(memberId)
        .update({
          'status': 'paid',
          'paidAt': FieldValue.serverTimestamp(),
          'paymentMethod': paymentMethod,
        });
  }

  Future<void> submitUtrNumber(
    String messId,
    String memberId,
    String month,
    String utr,
  ) async {
    await _db
        .collection('messes')
        .doc(messId)
        .collection('bills')
        .doc(month)
        .collection('records')
        .doc(memberId)
        .update({
      'status': 'pending_verification',
      'utrNumber': utr,
    });
  }

  Future<void> approveUtrBill(
    String messId,
    String memberId,
    String month,
  ) async {
    await _db
        .collection('messes')
        .doc(messId)
        .collection('bills')
        .doc(month)
        .collection('records')
        .doc(memberId)
        .update({
      'status': 'paid',
      'paidAt': FieldValue.serverTimestamp(),
      'paymentMethod': 'upi',
    });
  }

  Future<void> rejectUtrBill(
    String messId,
    String memberId,
    String month,
  ) async {
    await _db
        .collection('messes')
        .doc(messId)
        .collection('bills')
        .doc(month)
        .collection('records')
        .doc(memberId)
        .update({
      'status': 'due',
      'utrNumber': null,
    });
  }

  Stream<BillModel?> streamMemberBill(
    String messId,
    String memberId,
    String month,
  ) {
    return _db
        .collection('messes')
        .doc(messId)
        .collection('bills')
        .doc(month)
        .collection('records')
        .doc(memberId)
        .snapshots()
        .map(
          (doc) => doc.exists && doc.data() != null
              ? BillModel.fromJson(doc.data()!, doc.id)
              : null,
        );
  }

  Stream<List<BillModel>> streamAllBillsForMonth(String messId, String month) {
    return _db
        .collection('messes')
        .doc(messId)
        .collection('bills')
        .doc(month)
        .collection('records')
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => BillModel.fromJson(doc.data(), doc.id))
              .toList(),
        );
  }
}
