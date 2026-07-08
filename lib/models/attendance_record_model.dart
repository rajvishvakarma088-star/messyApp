import 'package:cloud_firestore/cloud_firestore.dart';

class AttendanceRecordModel {
  final String memberId;
  final String memberName;
  final String morningStatus; // "ate" | "skip" | "leave" | "pending"
  final String eveningStatus; // "ate" | "skip" | "leave" | "pending"
  final DateTime? markedAt;
  final String markedBy;

  AttendanceRecordModel({
    required this.memberId,
    required this.memberName,
    required this.morningStatus,
    required this.eveningStatus,
    this.markedAt,
    required this.markedBy,
  });

  factory AttendanceRecordModel.fromJson(
    Map<String, dynamic> json,
    String documentId,
  ) {
    return AttendanceRecordModel(
      memberId: json['memberId'] ?? (documentId.contains('_') ? documentId.split('_').first : documentId),
      memberName: json['memberName'] ?? '',
      morningStatus: json['morningStatus'] ?? 'pending',
      eveningStatus: json['eveningStatus'] ?? 'pending',
      markedAt: (json['markedAt'] as Timestamp?)?.toDate(),
      markedBy: json['markedBy'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'memberId': memberId,
      'memberName': memberName,
      'morningStatus': morningStatus,
      'eveningStatus': eveningStatus,
      'markedAt': markedAt != null ? Timestamp.fromDate(markedAt!) : null,
      'markedBy': markedBy,
    };
  }

  AttendanceRecordModel copyWith({
    String? morningStatus,
    String? eveningStatus,
    DateTime? markedAt,
    String? markedBy,
  }) {
    return AttendanceRecordModel(
      memberId: memberId,
      memberName: memberName,
      morningStatus: morningStatus ?? this.morningStatus,
      eveningStatus: eveningStatus ?? this.eveningStatus,
      markedAt: markedAt ?? this.markedAt,
      markedBy: markedBy ?? this.markedBy,
    );
  }
}
