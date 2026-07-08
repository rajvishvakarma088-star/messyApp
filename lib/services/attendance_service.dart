import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/attendance_record_model.dart';

class AttendanceService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static const Set<String> validMeals = {'morning', 'evening'};
  static const Set<String> validStatuses = {'ate', 'skip', 'leave', 'pending'};

  void _validateAttendanceInput(String meal, String status) {
    if (!validMeals.contains(meal)) {
      throw ArgumentError.value(meal, 'meal', 'Use morning or evening');
    }
    if (!validStatuses.contains(status)) {
      throw ArgumentError.value(
        status,
        'status',
        'Use ate, skip, leave, or pending',
      );
    }
  }

  Future<void> markAttendance({
    required String messId,
    required String date, // "YYYY-MM-DD"
    required String memberId,
    required String meal, // "morning" or "evening"
    required String status, // "ate" | "skip" | "leave" | "pending"
    required String markedBy,
    required String memberName,
  }) async {
    _validateAttendanceInput(meal, status);

    final docRef = _db
        .collection('messes')
        .doc(messId)
        .collection('attendance_records')
        .doc('${memberId}_$date');

    final docSnap = await docRef.get();
    final month = date.substring(0, 7); // Extract YYYY-MM

    if (docSnap.exists) {
      final data = docSnap.data();
      if (data != null && data['${meal}Status'] == 'leave' && status != 'leave') {
        throw Exception('Cannot update attendance: Resident is on approved leave.');
      }
      final updateData = {
        '${meal}Status': status,
        'markedAt': FieldValue.serverTimestamp(),
        'markedBy': markedBy,
      };
      await docRef.update(updateData);
    } else {
      await docRef.set({
        'memberId': memberId,
        'memberName': memberName,
        'date': date,
        'month': month,
        'morningStatus': meal == 'morning' ? status : 'pending',
        'eveningStatus': meal == 'evening' ? status : 'pending',
        'markedAt': FieldValue.serverTimestamp(),
        'markedBy': markedBy,
      });
    }
  }

  Future<void> batchMarkAttendance({
    required String messId,
    required String date,
    required Map<String, AttendanceRecordModel> records,
  }) async {
    final batch = _db.batch();
    final month = date.substring(0, 7); // Extract YYYY-MM

    for (var entry in records.entries) {
      _validateAttendanceInput('morning', entry.value.morningStatus);
      _validateAttendanceInput('evening', entry.value.eveningStatus);

      final docRef = _db
          .collection('messes')
          .doc(messId)
          .collection('attendance_records')
          .doc('${entry.key}_$date');

      final data = entry.value.toJson();
      data['memberId'] = entry.key;
      data['date'] = date;
      data['month'] = month;

      batch.set(docRef, {
        ...data,
        'markedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    await batch.commit();
  }

  Stream<List<AttendanceRecordModel>> streamDayAttendance(
    String messId,
    String date,
  ) {
    return _db
        .collection('messes')
        .doc(messId)
        .collection('attendance_records')
        .where('date', isEqualTo: date)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => AttendanceRecordModel.fromJson(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<Map<String, AttendanceRecordModel>> getMemberMonthAttendance(
    String messId,
    String memberId,
    String month, // "YYYY-MM"
  ) async {
    final Map<String, AttendanceRecordModel> results = {};
    try {
      final snap = await _db
          .collection('messes')
          .doc(messId)
          .collection('attendance_records')
          .where('memberId', isEqualTo: memberId)
          .where('month', isEqualTo: month)
          .get();

      for (var doc in snap.docs) {
        final data = doc.data();
        final date = data['date'] as String? ?? '';
        if (date.isNotEmpty) {
          results[date] = AttendanceRecordModel.fromJson(data, doc.id);
        }
      }
    } catch (e, st) {
      debugPrint('Error getting member month attendance: $e\n$st');
    }
    return results;
  }

  Stream<Map<String, AttendanceRecordModel>> streamMemberMonthAttendance(
    String messId,
    String memberId,
    String month,
  ) {
    return _db
        .collection('messes')
        .doc(messId)
        .collection('attendance_records')
        .where('memberId', isEqualTo: memberId)
        .where('month', isEqualTo: month)
        .snapshots()
        .map((snap) {
          final Map<String, AttendanceRecordModel> results = {};
          for (var doc in snap.docs) {
            final data = doc.data();
            final date = data['date'] as String? ?? '';
            if (date.isNotEmpty) {
              results[date] = AttendanceRecordModel.fromJson(data, doc.id);
            }
          }
          return results;
        });
  }
}
