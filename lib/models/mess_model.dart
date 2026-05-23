import 'package:cloud_firestore/cloud_firestore.dart';

class MessModel {
  final String id;
  final String name;
  final String address;
  final String ownerId;
  final String ownerPhone;
  final String upiId;
  final double monthlyPlanFull;
  final double monthlyPlanHalf;
  final double morningMealRate;
  final double eveningMealRate;
  final double maintenanceCharge;
  final int maxLeavesPerMonth;
  final DateTime createdAt;

  MessModel({
    required this.id,
    required this.name,
    required this.address,
    required this.ownerId,
    required this.ownerPhone,
    required this.upiId,
    required this.monthlyPlanFull,
    required this.monthlyPlanHalf,
    required this.morningMealRate,
    required this.eveningMealRate,
    required this.maintenanceCharge,
    required this.maxLeavesPerMonth,
    required this.createdAt,
  });

  String get joinCode => id.substring(0, 6).toUpperCase();

  factory MessModel.fromJson(Map<String, dynamic> json, String documentId) {
    return MessModel(
      id: documentId,
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      ownerId: json['ownerId'] ?? '',
      ownerPhone: json['ownerPhone'] ?? '',
      upiId: json['upiId'] ?? '',
      monthlyPlanFull: (json['monthlyPlanFull'] as num?)?.toDouble() ?? 0.0,
      monthlyPlanHalf: (json['monthlyPlanHalf'] as num?)?.toDouble() ?? 0.0,
      morningMealRate: (json['morningMealRate'] as num?)?.toDouble() ?? 0.0,
      eveningMealRate: (json['eveningMealRate'] as num?)?.toDouble() ?? 0.0,
      maintenanceCharge: (json['maintenanceCharge'] as num?)?.toDouble() ?? 0.0,
      maxLeavesPerMonth: json['maxLeavesPerMonth'] as int? ?? 10,
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'address': address,
      'ownerId': ownerId,
      'ownerPhone': ownerPhone,
      'upiId': upiId,
      'monthlyPlanFull': monthlyPlanFull,
      'monthlyPlanHalf': monthlyPlanHalf,
      'morningMealRate': morningMealRate,
      'eveningMealRate': eveningMealRate,
      'maintenanceCharge': maintenanceCharge,
      'maxLeavesPerMonth': maxLeavesPerMonth,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
