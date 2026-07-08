import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/mess_model.dart';

class MessService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> createMess(MessModel mess) async {
    final joinCode = mess.id.substring(0, 6).toUpperCase();
    final data = mess.toJson();
    data['joinCode'] = joinCode;

    await _db.collection('messes').doc(mess.id).set(data);
  }

  Future<MessModel?> getMess(String messId) async {
    try {
      final doc = await _db.collection('messes').doc(messId).get();
      if (doc.exists && doc.data() != null) {
        return MessModel.fromJson(doc.data()!, doc.id);
      }
    } catch (e) {
      debugPrint('Error getting mess: $e');
    }
    return null;
  }

  Future<MessModel?> getMessByJoinCode(String joinCode) async {
    try {
      final query = await _db
          .collection('messes')
          .where('joinCode', isEqualTo: joinCode.toUpperCase())
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        final doc = query.docs.first;
        return MessModel.fromJson(doc.data(), doc.id);
      }
    } catch (e) {
      debugPrint('Error finding mess by join code: $e');
    }
    return null;
  }
}
