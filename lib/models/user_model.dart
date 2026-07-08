class UserModel {
  final String uid;
  final String name;
  final String phone;
  final String email;
  final String role; // "owner" | "member"
  final String messId;
  final String? memberId;
  final String? fcmToken;

  UserModel({
    required this.uid,
    required this.name,
    required this.phone,
    required this.email,
    required this.role,
    required this.messId,
    this.memberId,
    this.fcmToken,
  });

  factory UserModel.fromJson(Map<String, dynamic> json, String documentId) {
    return UserModel(
      uid: documentId,
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'member',
      messId: json['messId'] ?? '',
      memberId: json['memberId'],
      fcmToken: json['fcmToken'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phone,
      'email': email,
      'role': role,
      'messId': messId,
      'memberId': memberId,
      'fcmToken': fcmToken,
    };
  }

  UserModel copyWith({
    String? name,
    String? phone,
    String? email,
    String? role,
    String? messId,
    String? memberId,
    String? fcmToken,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      role: role ?? this.role,
      messId: messId ?? this.messId,
      memberId: memberId ?? this.memberId,
      fcmToken: fcmToken ?? this.fcmToken,
    );
  }
}
