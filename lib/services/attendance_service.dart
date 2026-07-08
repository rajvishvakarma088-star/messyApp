import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../core/utils/date_utils.dart';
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
        .collection('attendance')
        .doc(date)
        .collection('records')
        .doc(memberId);

    await docRef.parent.parent?.set({
      'date': date,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    final docSnap = await docRef.get();

    if (docSnap.exists) {
      final updateData = {
        '${meal}Status': status,
        'markedAt': FieldValue.serverTimestamp(),
        'markedBy': markedBy,
      };
      await docRef.update(updateData);
    } else {
      await docRef.set({
        'memberName': memberName,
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
    final dateRef = _db
        .collection('messes')
        .doc(messId)
        .collection('attendance')
        .doc(date);

    batch.set(dateRef, {
      'date': date,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    for (var entry in records.entries) {
      _validateAttendanceInput('morning', entry.value.morningStatus);
      _validateAttendanceInput('evening', entry.value.eveningStatus);

      final docRef = _db
          .collection('messes')
          .doc(messId)
          .collection('attendance')
          .doc(date)
          .collection('records')
          .doc(entry.key);
      batch.set(docRef, {
        ...entry.value.toJson(),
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
        .collection('attendance')
        .doc(date)
        .collection('records')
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
      final days = AppDateUtils.getDaysInMonth(month);

      for (final day in days) {
        final date = AppDateUtils.formatDateForDb(day);
        final recordDoc = await _db
            .collection('messes')
            .doc(messId)
            .collection('attendance')
            .doc(date)
            .collection('records')
            .doc(memberId)
            .get();

        if (recordDoc.exists && recordDoc.data() != null) {
          results[date] = AttendanceRecordModel.fromJson(
            recordDoc.data()!,
            recordDoc.id,
          );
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
    final controller = StreamController<Map<String, AttendanceRecordModel>>();
    final records = <String, AttendanceRecordModel>{};
    final subscriptions =
        <StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>>[];
    final initializedDates = <String>{};
    final days = AppDateUtils.getDaysInMonth(month);

    void emitIfReady() {
      if (!controller.isClosed && initializedDates.length >= days.length) {
        controller.add(Map.unmodifiable(records));
      }
    }

    for (final day in days) {
      final date = AppDateUtils.formatDateForDb(day);
      final sub = _db
          .collection('messes')
          .doc(messId)
          .collection('attendance')
          .doc(date)
          .collection('records')
          .doc(memberId)
          .snapshots()
          .listen(
            (doc) {
              initializedDates.add(date);
              if (doc.exists && doc.data() != null) {
                records[date] = AttendanceRecordModel.fromJson(
                  doc.data()!,
                  doc.id,
                );
              } else {
                records.remove(date);
              }
              emitIfReady();
            },
            onError: (Object error, StackTrace stackTrace) {
              if (!controller.isClosed) {
                controller.addError(error, stackTrace);
              }
            },
          );

      subscriptions.add(sub);
    }

    controller.onCancel = () async {
      for (final sub in subscriptions) {
        await sub.cancel();
      }
    };

    return controller.stream;
  }
}
