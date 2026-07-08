import 'package:cloud_firestore/cloud_firestore.dart';

class BillModel {
  final String memberId;
  final String memberName;
  final String month; // "YYYY-MM"
  final String plan;
  final double planCost;
  final int morningMealsAttended;
  final int eveningMealsAttended;
  final double morningAmount;
  final double eveningAmount;
  final double leaveSavings;
  final double maintenanceCharge;
  final double totalAmount;
  final String status; // "due" | "paid" | "partial" | "pending_verification"
  final DateTime? paidAt;
  final String? paymentMethod; // "upi" | "cash" | "online"
  final String? utrNumber; // 12-digit transaction reference

  BillModel({
    required this.memberId,
    required this.memberName,
    required this.month,
    required this.plan,
    required this.planCost,
    required this.morningMealsAttended,
    required this.eveningMealsAttended,
    required this.morningAmount,
    required this.eveningAmount,
    required this.leaveSavings,
    required this.maintenanceCharge,
    required this.totalAmount,
    required this.status,
    this.paidAt,
    this.paymentMethod,
    this.utrNumber,
  });

  factory BillModel.fromJson(Map<String, dynamic> json, String documentId) {
    return BillModel(
      memberId: documentId,
      memberName: json['memberName'] ?? '',
      month: json['month'] ?? '',
      plan: json['plan'] ?? 'full',
      planCost: (json['planCost'] as num?)?.toDouble() ?? 0.0,
      morningMealsAttended: json['morningMealsAttended'] as int? ?? 0,
      eveningMealsAttended: json['eveningMealsAttended'] as int? ?? 0,
      morningAmount: (json['morningAmount'] as num?)?.toDouble() ?? 0.0,
      eveningAmount: (json['eveningAmount'] as num?)?.toDouble() ?? 0.0,
      leaveSavings: (json['leaveSavings'] as num?)?.toDouble() ?? 0.0,
      maintenanceCharge: (json['maintenanceCharge'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] ?? 'due',
      paidAt: (json['paidAt'] as Timestamp?)?.toDate(),
      paymentMethod: json['paymentMethod'],
      utrNumber: json['utrNumber'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'memberName': memberName,
      'month': month,
      'plan': plan,
      'planCost': planCost,
      'morningMealsAttended': morningMealsAttended,
      'eveningMealsAttended': eveningMealsAttended,
      'morningAmount': morningAmount,
      'eveningAmount': eveningAmount,
      'leaveSavings': leaveSavings,
      'maintenanceCharge': maintenanceCharge,
      'totalAmount': totalAmount,
      'status': status,
      'paidAt': paidAt != null ? Timestamp.fromDate(paidAt!) : null,
      'paymentMethod': paymentMethod,
      'utrNumber': utrNumber,
    };
  }

  BillModel copyWith({
    String? memberName,
    String? month,
    String? plan,
    double? planCost,
    int? morningMealsAttended,
    int? eveningMealsAttended,
    double? morningAmount,
    double? eveningAmount,
    double? leaveSavings,
    double? maintenanceCharge,
    double? totalAmount,
    String? status,
    DateTime? paidAt,
    String? paymentMethod,
    String? utrNumber,
    bool clearPayment = false,
  }) {
    return BillModel(
      memberId: memberId,
      memberName: memberName ?? this.memberName,
      month: month ?? this.month,
      plan: plan ?? this.plan,
      planCost: planCost ?? this.planCost,
      morningMealsAttended: morningMealsAttended ?? this.morningMealsAttended,
      eveningMealsAttended: eveningMealsAttended ?? this.eveningMealsAttended,
      morningAmount: morningAmount ?? this.morningAmount,
      eveningAmount: eveningAmount ?? this.eveningAmount,
      leaveSavings: leaveSavings ?? this.leaveSavings,
      maintenanceCharge: maintenanceCharge ?? this.maintenanceCharge,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      paidAt: clearPayment ? null : paidAt ?? this.paidAt,
      paymentMethod: clearPayment ? null : paymentMethod ?? this.paymentMethod,
      utrNumber: clearPayment ? null : utrNumber ?? this.utrNumber,
    );
  }
}
