import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/leave_model.dart';
import '../models/attendance_record_model.dart';
import '../core/utils/date_utils.dart';

class LeaveService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<String> applyLeave(String messId, LeaveModel leave) async {
    final docRef = _db
        .collection('messes')
        .doc(messId)
        .collection('leaves')
        .doc(); // Generate random auto-ID
    
    final leaveData = leave.toJson();
    // We store the ID inside the document too
    await docRef.set(leaveData);
    return docRef.id;
  }

  Future<void> approveLeave(String messId, String leaveId, String reviewerId) async {
    final leaveRef = _db
        .collection('messes')
        .doc(messId)
        .collection('leaves')
        .doc(leaveId);

    final leaveSnap = await leaveRef.get();
    if (!leaveSnap.exists || leaveSnap.data() == null) return;

    final leave = LeaveModel.fromJson(leaveSnap.data()!, leaveSnap.id);

    // Update status
    await leaveRef.update({
      'status': 'approved',
      'reviewedAt': FieldValue.serverTimestamp(),
      'reviewedBy': reviewerId,
    });

    // Flip attendance records to "leave" status for the date range
    final start = AppDateUtils.parseDbDate(leave.fromDate);
    final end = AppDateUtils.parseDbDate(leave.toDate);

    final batch = _db.batch();

    for (int i = 0; i <= end.difference(start).inDays; i++) {
      final date = AppDateUtils.formatDateForDb(start.add(Duration(days: i)));
      final recRef = _db
          .collection('messes')
          .doc(messId)
          .collection('attendance')
          .doc(date)
          .collection('records')
          .doc(leave.memberId);

      final recSnap = await recRef.get();
      final String morningVal = (leave.leaveType == 'both' || leave.leaveType == 'morning') ? 'leave' : 'pending';
      final String eveningVal = (leave.leaveType == 'both' || leave.leaveType == 'evening') ? 'leave' : 'pending';

      if (recSnap.exists && recSnap.data() != null) {
        final existing = AttendanceRecordModel.fromJson(recSnap.data()!, recSnap.id);
        batch.update(recRef, {
          'morningStatus': leave.leaveType == 'both' || leave.leaveType == 'morning' ? 'leave' : existing.morningStatus,
          'eveningStatus': leave.leaveType == 'both' || leave.leaveType == 'evening' ? 'leave' : existing.eveningStatus,
          'markedAt': FieldValue.serverTimestamp(),
          'markedBy': reviewerId,
        });
      } else {
        final newRecord = AttendanceRecordModel(
          memberId: leave.memberId,
          memberName: leave.memberName,
          morningStatus: morningVal,
          eveningStatus: eveningVal,
          markedAt: DateTime.now(),
          markedBy: reviewerId,
        );
        batch.set(recRef, newRecord.toJson());
      }
    }

    await batch.commit();
  }

  Future<void> rejectLeave(String messId, String leaveId, String reviewerId) async {
    await _db
        .collection('messes')
        .doc(messId)
        .collection('leaves')
        .doc(leaveId)
        .update({
      'status': 'rejected',
      'reviewedAt': FieldValue.serverTimestamp(),
      'reviewedBy': reviewerId,
    });
  }

  Stream<List<LeaveModel>> streamMemberLeaves(String messId, String memberId) {
    return _db
        .collection('messes')
        .doc(messId)
        .collection('leaves')
        .where('memberId', isEqualTo: memberId)
        .orderBy('appliedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => LeaveModel.fromJson(doc.data(), doc.id))
            .toList());
  }

  Stream<List<LeaveModel>> streamAllPendingLeaves(String messId) {
    return _db
        .collection('messes')
        .doc(messId)
        .collection('leaves')
        .where('status', isEqualTo: 'pending')
        .orderBy('appliedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => LeaveModel.fromJson(doc.data(), doc.id))
            .toList());
  }

  Stream<List<LeaveModel>> streamAllLeaves(String messId) {
    return _db
        .collection('messes')
        .doc(messId)
        .collection('leaves')
        .orderBy('appliedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => LeaveModel.fromJson(doc.data(), doc.id))
            .toList());
  }
}
