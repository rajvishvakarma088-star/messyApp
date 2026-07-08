import 'package:cloud_firestore/cloud_firestore.dart';

class MemberModel {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String plan; // 'full' or 'half'
  final String? avatarUrl;
  final String? userId;
  final DateTime joinDate;
  final bool isActive;
  final String role; // 'member' or 'owner'

  MemberModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.plan,
    this.avatarUrl,
    this.userId,
    required this.joinDate,
    required this.isActive,
    required this.role,
  });

  factory MemberModel.fromJson(Map<String, dynamic> json, String documentId) {
    return MemberModel(
      id: documentId,
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      plan: json['plan'] ?? 'full',
      avatarUrl: json['avatarUrl'],
      userId: json['userId'],
      joinDate: (json['joinDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isActive: json['isActive'] ?? true,
      role: json['role'] ?? 'member',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phone,
      'email': email,
      'plan': plan,
      'avatarUrl': avatarUrl,
      'userId': userId,
      'joinDate': Timestamp.fromDate(joinDate),
      'isActive': isActive,
      'role': role,
    };
  }
}
