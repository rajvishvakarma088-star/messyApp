import 'package:cloud_firestore/cloud_firestore.dart';

class AppNotificationModel {
  final String id;
  final String recipientId;
  final String title;
  final String body;
  final String type;
  final String? route;
  final String? senderId;
  final String? messId;
  final String? actionId;
  final DateTime createdAt;
  final DateTime? readAt;

  const AppNotificationModel({
    required this.id,
    required this.recipientId,
    required this.title,
    required this.body,
    required this.type,
    this.route,
    this.senderId,
    this.messId,
    this.actionId,
    required this.createdAt,
    this.readAt,
  });

  bool get isRead => readAt != null;

  factory AppNotificationModel.fromJson(
    Map<String, dynamic> json,
    String documentId,
  ) {
    return AppNotificationModel(
      id: documentId,
      recipientId: json['recipientId'] ?? '',
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      type: json['type'] ?? 'general',
      route: json['route'],
      senderId: json['senderId'],
      messId: json['messId'],
      actionId: json['actionId'],
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      readAt: (json['readAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'recipientId': recipientId,
      'title': title,
      'body': body,
      'type': type,
      'route': route,
      'senderId': senderId,
      'messId': messId,
      'actionId': actionId,
      'createdAt': Timestamp.fromDate(createdAt),
      'readAt': readAt != null ? Timestamp.fromDate(readAt!) : null,
    };
  }
}
