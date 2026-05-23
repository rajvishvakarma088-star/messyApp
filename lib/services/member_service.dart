import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/member_model.dart';

class MemberService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> addMember(String messId, MemberModel member) async {
    await _db
        .collection('messes')
        .doc(messId)
        .collection('members')
        .doc(member.id)
        .set(member.toJson());
  }

  Future<MemberModel?> getMember(String messId, String memberId) async {
    final doc = await _db
        .collection('messes')
        .doc(messId)
        .collection('members')
        .doc(memberId)
        .get();
    if (doc.exists && doc.data() != null) {
      return MemberModel.fromJson(doc.data()!, doc.id);
    }
    return null;
  }

  Stream<List<MemberModel>> streamMembers(String messId) {
    return _db
        .collection('messes')
        .doc(messId)
        .collection('members')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MemberModel.fromJson(doc.data(), doc.id))
            .toList());
  }

  Future<void> updateMember(String messId, String memberId, Map<String, dynamic> data) async {
    await _db
        .collection('messes')
        .doc(messId)
        .collection('members')
        .doc(memberId)
        .update(data);
  }

  Future<void> setMemberActiveStatus(String messId, String memberId, bool isActive) async {
    await updateMember(messId, memberId, {'isActive': isActive});
  }
}
