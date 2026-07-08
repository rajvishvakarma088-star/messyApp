import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/menu_model.dart';
import '../models/menu_rating_model.dart';

class MenuService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> updateMenu(String messId, MenuModel menu) async {
    await _db
        .collection('messes')
        .doc(messId)
        .collection('menu')
        .doc(menu.date)
        .set(menu.toJson());
  }

  Future<MenuModel?> getMenuForDate(String messId, String date) async {
    final doc = await _db
        .collection('messes')
        .doc(messId)
        .collection('menu')
        .doc(date)
        .get();
    if (doc.exists && doc.data() != null) {
      return MenuModel.fromJson(doc.data()!, doc.id);
    }
    return null;
  }

  Stream<MenuModel?> streamMenuForDate(String messId, String date) {
    return _db
        .collection('messes')
        .doc(messId)
        .collection('menu')
        .doc(date)
        .snapshots()
        .map(
          (doc) => doc.exists && doc.data() != null
              ? MenuModel.fromJson(doc.data()!, doc.id)
              : null,
        );
  }

  Stream<List<MenuModel>> streamWeeklyMenu(String messId, List<String> dates) {
    if (dates.isEmpty) return Stream.value([]);

    // Sort dates to ensure consistent filtering
    final sortedDates = List<String>.from(dates)..sort();
    final firstDate = sortedDates.first;
    final lastDate = sortedDates.last;

    return _db
        .collection('messes')
        .doc(messId)
        .collection('menu')
        .where(FieldPath.documentId, isGreaterThanOrEqualTo: firstDate)
        .where(FieldPath.documentId, isLessThanOrEqualTo: lastDate)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => MenuModel.fromJson(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> rateMeal({
    required String messId,
    required String date,
    required String memberId,
    int? morningRating,
    int? eveningRating,
    String? comment,
  }) async {
    final rating = MenuRatingModel(
      memberId: memberId,
      morningRating: morningRating,
      eveningRating: eveningRating,
      comment: comment,
      ratedAt: DateTime.now(),
    );

    await _db
        .collection('messes')
        .doc(messId)
        .collection('menu')
        .doc(date)
        .collection('ratings')
        .doc(memberId)
        .set(rating.toJson());
  }

  Stream<List<MenuRatingModel>> streamRatingsForDate(
    String messId,
    String date,
  ) {
    return _db
        .collection('messes')
        .doc(messId)
        .collection('menu')
        .doc(date)
        .collection('ratings')
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => MenuRatingModel.fromJson(doc.data(), doc.id))
              .toList(),
        );
  }
}
