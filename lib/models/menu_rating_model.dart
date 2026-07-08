import 'package:cloud_firestore/cloud_firestore.dart';

class MenuRatingModel {
  final String memberId;
  final int? morningRating;
  final int? eveningRating;
  final String? comment;
  final DateTime ratedAt;

  MenuRatingModel({
    required this.memberId,
    this.morningRating,
    this.eveningRating,
    this.comment,
    required this.ratedAt,
  });

  factory MenuRatingModel.fromJson(
    Map<String, dynamic> json,
    String documentId,
  ) {
    return MenuRatingModel(
      memberId: documentId,
      morningRating: json['morningRating'] as int?,
      eveningRating: json['eveningRating'] as int?,
      comment: json['comment'],
      ratedAt: (json['ratedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'morningRating': morningRating,
      'eveningRating': eveningRating,
      'comment': comment,
      'ratedAt': Timestamp.fromDate(ratedAt),
    };
  }
}
