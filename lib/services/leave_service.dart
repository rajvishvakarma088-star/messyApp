import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/leave_model.dart';
import '../models/attendance_record_model.dart';
import '../core/utils/date_utils.dart';

class LeaveValidationException implements Exception {
  final String message;

  const LeaveValidationException(this.message);

  @override
  String toString() => message;
}

class LeaveService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static const Set<String> _activeLeaveStatuses = {'pending', 'approved'};

  DateTime _dateOnly(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  bool _rangesOverlap(
    DateTime firstStart,
    DateTime firstEnd,
    DateTime secondStart,
    DateTime secondEnd,
  ) {
    return !firstEnd.isBefore(secondStart) && !secondEnd.isBefore(firstStart);
  }

  bool _leaveTypesOverlap(String first, String second) {
    return first == 'both' || second == 'both' || first == second;
  }

  String _formatLeaveType(String leaveType) {
    switch (leaveType) {
      case 'morning':
        return 'morning meal';
      case 'evening':
        return 'evening meal';
      default:
        return 'both meals';
    }
  }

  String _formatLeavePeriod(LeaveModel leave) {
    final from = AppDateUtils.formatDisplayDate(
      AppDateUtils.parseDbDate(leave.fromDate),
    );
    final to = AppDateUtils.formatDisplayDate(
      AppDateUtils.parseDbDate(leave.toDate),
    );

    if (leave.fromDate == leave.toDate) {
      return 'on $from';
    }

    return 'from $from to $to';
  }

  List<String> _monthsTouched(DateTime start, DateTime end) {
    final months = <String>[];
    var cursor = DateTime(start.year, start.month);
    final last = DateTime(end.year, end.month);

    while (!cursor.isAfter(last)) {
      months.add(AppDateUtils.formatMonthForDb(cursor));
      cursor = DateTime(cursor.year, cursor.month + 1);
    }

    return months;
  }

  Future<void> _validateLeaveRequest(
    String messId,
    LeaveModel leave,
    int? maxLeavesPerMonth,
  ) async {
    if (leave.status != 'pending') {
      throw const LeaveValidationException(
        'New leave requests must start as pending.',
      );
    }

    final start = _dateOnly(AppDateUtils.parseDbDate(leave.fromDate));
    final end = _dateOnly(AppDateUtils.parseDbDate(leave.toDate));

    if (end.isBefore(start)) {
      throw const LeaveValidationException(
        'Leave end date cannot be before the start date.',
      );
    }

    final existingSnap = await _db
        .collection('messes')
        .doc(messId)
        .collection('leaves')
        .where('memberId', isEqualTo: leave.memberId)
        .get();

    final existingLeaves = existingSnap.docs
        .map((doc) => LeaveModel.fromJson(doc.data(), doc.id))
        .where((item) => _activeLeaveStatuses.contains(item.status))
        .toList();

    for (final existing in existingLeaves) {
      final existingStart = _dateOnly(
        AppDateUtils.parseDbDate(existing.fromDate),
      );
      final existingEnd = _dateOnly(AppDateUtils.parseDbDate(existing.toDate));
      final overlapsDates = _rangesOverlap(
        start,
        end,
        existingStart,
        existingEnd,
      );

      if (overlapsDates &&
          _leaveTypesOverlap(leave.leaveType, existing.leaveType)) {
        throw LeaveValidationException(
          'You already have an ${existing.status} leave '
          '${_formatLeavePeriod(existing)} for ${_formatLeaveType(existing.leaveType)}.',
        );
      }
    }

    if (maxLeavesPerMonth == null) return;

    for (final month in _monthsTouched(start, end)) {
      final requestedDays = AppDateUtils.getDaysOverlap(
        leave.fromDate,
        leave.toDate,
        month,
      );
      var reservedDays = requestedDays;

      for (final existing in existingLeaves) {
        reservedDays += AppDateUtils.getDaysOverlap(
          existing.fromDate,
          existing.toDate,
          month,
        );
      }

      if (reservedDays > maxLeavesPerMonth) {
        throw LeaveValidationException(
          'Leave balance exceeded for ${AppDateUtils.formatDisplayMonth(month)}.',
        );
      }
    }
  }

  Future<String> applyLeave(
    String messId,
    LeaveModel leave, {
    int? maxLeavesPerMonth,
  }) async {
    await _validateLeaveRequest(messId, leave, maxLeavesPerMonth);

    final docRef = _db
        .collection('messes')
        .doc(messId)
        .collection('leaves')
        .doc(); // Generate random auto-ID

    final leaveData = leave.toJson();
    leaveData['status'] = 'pending';
    leaveData['daysCount'] =
        AppDateUtils.parseDbDate(
          leave.toDate,
        ).difference(AppDateUtils.parseDbDate(leave.fromDate)).inDays +
        1;
    leaveData['appliedAt'] = FieldValue.serverTimestamp();

    await docRef.set(leaveData);
    return docRef.id;
  }

  Future<void> approveLeave(
    String messId,
    String leaveId,
    String reviewerId,
  ) async {
    final leaveRef = _db
        .collection('messes')
        .doc(messId)
        .collection('leaves')
        .doc(leaveId);

    final leaveSnap = await leaveRef.get();
    if (!leaveSnap.exists || leaveSnap.data() == null) return;

    final leave = LeaveModel.fromJson(leaveSnap.data()!, leaveSnap.id);
    if (leave.status != 'pending') {
      throw StateError('Only pending leave requests can be approved.');
    }

    final batch = _db.batch();

    batch.update(leaveRef, {
      'status': 'approved',
      'reviewedAt': FieldValue.serverTimestamp(),
      'reviewedBy': reviewerId,
    });

    // Flip attendance records to "leave" status for the date range
    final start = AppDateUtils.parseDbDate(leave.fromDate);
    final end = AppDateUtils.parseDbDate(leave.toDate);

    for (int i = 0; i <= end.difference(start).inDays; i++) {
      final date = AppDateUtils.formatDateForDb(start.add(Duration(days: i)));
      final recRef = _db
          .collection('messes')
          .doc(messId)
          .collection('attendance_records')
          .doc('${leave.memberId}_$date');

      final recSnap = await recRef.get();
      final markMorning =
          leave.leaveType == 'both' || leave.leaveType == 'morning';
      final markEvening =
          leave.leaveType == 'both' || leave.leaveType == 'evening';

      if (recSnap.exists && recSnap.data() != null) {
        final existing = AttendanceRecordModel.fromJson(
          recSnap.data()!,
          recSnap.id,
        );
        batch.update(recRef, {
          'morningStatus': markMorning && existing.morningStatus != 'ate'
              ? 'leave'
              : existing.morningStatus,
          'eveningStatus': markEvening && existing.eveningStatus != 'ate'
              ? 'leave'
              : existing.eveningStatus,
          'markedAt': FieldValue.serverTimestamp(),
          'markedBy': reviewerId,
        });
      } else {
        final newRecord = AttendanceRecordModel(
          memberId: leave.memberId,
          memberName: leave.memberName,
          morningStatus: markMorning ? 'leave' : 'pending',
          eveningStatus: markEvening ? 'leave' : 'pending',
          markedAt: DateTime.now(),
          markedBy: reviewerId,
        );
        final month = date.substring(0, 7); // Extract YYYY-MM
        batch.set(recRef, {
          ...newRecord.toJson(),
          'date': date,
          'month': month,
          'markedAt': FieldValue.serverTimestamp(),
        });
      }
    }

    await batch.commit();
  }

  Future<void> rejectLeave(
    String messId,
    String leaveId,
    String reviewerId,
  ) async {
    final leaveRef = _db
        .collection('messes')
        .doc(messId)
        .collection('leaves')
        .doc(leaveId);

    final leaveSnap = await leaveRef.get();
    if (!leaveSnap.exists || leaveSnap.data() == null) return;

    final leave = LeaveModel.fromJson(leaveSnap.data()!, leaveSnap.id);
    if (leave.status != 'pending') {
      throw StateError('Only pending leave requests can be rejected.');
    }

    await leaveRef.update({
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
        .map(
          (snap) => snap.docs
              .map((doc) => LeaveModel.fromJson(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<List<LeaveModel>> streamAllPendingLeaves(String messId) {
    return _db
        .collection('messes')
        .doc(messId)
        .collection('leaves')
        .where('status', isEqualTo: 'pending')
        .orderBy('appliedAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => LeaveModel.fromJson(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<List<LeaveModel>> streamAllLeaves(String messId) {
    return _db
        .collection('messes')
        .doc(messId)
        .collection('leaves')
        .orderBy('appliedAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => LeaveModel.fromJson(doc.data(), doc.id))
              .toList(),
        );
  }
}
