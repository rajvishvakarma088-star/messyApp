import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/attendance_record_model.dart';

class AttendanceService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> markAttendance({
    required String messId,
    required String date, // "YYYY-MM-DD"
    required String memberId,
    required String meal, // "morning" or "evening"
    required String status, // "ate" | "skip" | "leave" | "pending"
    required String markedBy,
    required String memberName,
  }) async {
    final docRef = _db
        .collection('messes')
        .doc(messId)
        .collection('attendance')
        .doc(date)
        .collection('records')
        .doc(memberId);

    final docSnap = await docRef.get();

    if (docSnap.exists) {
      final updateData = {
        '${meal}Status': status,
        'markedAt': FieldValue.serverTimestamp(),
        'markedBy': markedBy,
      };
      await docRef.update(updateData);
    } else {
      final newRecord = AttendanceRecordModel(
        memberId: memberId,
        memberName: memberName,
        morningStatus: meal == 'morning' ? status : 'pending',
        eveningStatus: meal == 'evening' ? status : 'pending',
        markedAt: DateTime.now(),
        markedBy: markedBy,
      );
      await docRef.set(newRecord.toJson());
    }
  }

  Future<void> batchMarkAttendance({
    required String messId,
    required String date,
    required Map<String, AttendanceRecordModel> records,
  }) async {
    final batch = _db.batch();
    for (var entry in records.entries) {
      final docRef = _db
          .collection('messes')
          .doc(messId)
          .collection('attendance')
          .doc(date)
          .collection('records')
          .doc(entry.key);
      batch.set(docRef, entry.value.toJson());
    }
    await batch.commit();
  }

  Stream<List<AttendanceRecordModel>> streamDayAttendance(String messId, String date) {
    return _db
        .collection('messes')
        .doc(messId)
        .collection('attendance')
        .doc(date)
        .collection('records')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => AttendanceRecordModel.fromJson(doc.data(), doc.id))
            .toList());
  }

  Future<Map<String, AttendanceRecordModel>> getMemberMonthAttendance(
    String messId,
    String memberId,
    String month, // "YYYY-MM"
  ) async {
    final Map<String, AttendanceRecordModel> results = {};
    try {
      // Since Firestore collections can be deeply nested, we can query dates in the month.
      // E.g. dates start from "month-01" to "month-31".
      final attendanceRef = _db
          .collection('messes')
          .doc(messId)
          .collection('attendance');
      
      final querySnapshot = await attendanceRef
          .where(FieldPath.documentId, isGreaterThanOrEqualTo: '$month-01')
          .where(FieldPath.documentId, isLessThanOrEqualTo: '$month-31')
          .get();

      for (var dateDoc in querySnapshot.docs) {
        final date = dateDoc.id;
        final recordDoc = await dateDoc.reference.collection('records').doc(memberId).get();
        if (recordDoc.exists && recordDoc.data() != null) {
          results[date] = AttendanceRecordModel.fromJson(recordDoc.data()!, recordDoc.id);
        }
      }
    } catch (e) {
      print('Error getting member month attendance: $e');
    }
    return results;
  }
}
