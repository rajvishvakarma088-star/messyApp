import 'package:cloud_firestore/cloud_firestore.dart';

class LeaveModel {
  final String id;
  final String memberId;
  final String memberName;
  final String fromDate; // "YYYY-MM-DD"
  final String toDate; // "YYYY-MM-DD"
  final String leaveType; // "both" | "morning" | "evening"
  final String reason;
  final String status; // "pending" | "approved" | "rejected"
  final DateTime appliedAt;
  final DateTime? reviewedAt;
  final String? reviewedBy;
  final int daysCount;

  LeaveModel({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.fromDate,
    required this.toDate,
    required this.leaveType,
    required this.reason,
    required this.status,
    required this.appliedAt,
    this.reviewedAt,
    this.reviewedBy,
    required this.daysCount,
  });

  factory LeaveModel.fromJson(Map<String, dynamic> json, String documentId) {
    return LeaveModel(
      id: documentId,
      memberId: json['memberId'] ?? '',
      memberName: json['memberName'] ?? '',
      fromDate: json['fromDate'] ?? '',
      toDate: json['toDate'] ?? '',
      leaveType: json['leaveType'] ?? 'both',
      reason: json['reason'] ?? '',
      status: json['status'] ?? 'pending',
      appliedAt: (json['appliedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      reviewedAt: (json['reviewedAt'] as Timestamp?)?.toDate(),
      reviewedBy: json['reviewedBy'],
      daysCount: json['daysCount'] as int? ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'memberId': memberId,
      'memberName': memberName,
      'fromDate': fromDate,
      'toDate': toDate,
      'leaveType': leaveType,
      'reason': reason,
      'status': status,
      'appliedAt': Timestamp.fromDate(appliedAt),
      'reviewedAt': reviewedAt != null ? Timestamp.fromDate(reviewedAt!) : null,
      'reviewedBy': reviewedBy,
      'daysCount': daysCount,
    };
  }

  LeaveModel copyWith({
    String? status,
    DateTime? reviewedAt,
    String? reviewedBy,
  }) {
    return LeaveModel(
      id: id,
      memberId: memberId,
      memberName: memberName,
      fromDate: fromDate,
      toDate: toDate,
      leaveType: leaveType,
      reason: reason,
      status: status ?? this.status,
      appliedAt: appliedAt,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      reviewedBy: reviewedBy ?? this.reviewedBy,
      daysCount: daysCount,
    );
  }
}
