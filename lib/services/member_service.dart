import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/member_model.dart';

class MemberService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  bool _isClaimedByAnotherUser(MemberModel member, String uid) {
    final linkedUserId = member.userId?.trim() ?? '';
    return linkedUserId.isNotEmpty && linkedUserId != uid;
  }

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

  Future<MemberModel?> getMemberForUser({
    required String messId,
    required String uid,
    String? linkedMemberId,
    required String phone,
    required String email,
  }) async {
    final storedMemberId = linkedMemberId?.trim() ?? '';
    if (storedMemberId.isNotEmpty) {
      final linkedMember = await getMember(messId, storedMemberId);
      if (linkedMember != null && !_isClaimedByAnotherUser(linkedMember, uid)) {
        return linkedMember;
      }
    }

    final directMember = await getMember(messId, uid);
    if (directMember != null && !_isClaimedByAnotherUser(directMember, uid)) {
      return directMember;
    }

    final normalizedPhone = phone.trim();
    if (normalizedPhone.isNotEmpty) {
      final byPhone = await _db
          .collection('messes')
          .doc(messId)
          .collection('members')
          .where('phone', isEqualTo: normalizedPhone)
          .limit(5)
          .get();

      for (final doc in byPhone.docs) {
        final member = MemberModel.fromJson(doc.data(), doc.id);
        if (!_isClaimedByAnotherUser(member, uid)) {
          return member;
        }
      }
    }

    final normalizedEmail = email.trim();
    if (normalizedEmail.isNotEmpty) {
      final byEmail = await _db
          .collection('messes')
          .doc(messId)
          .collection('members')
          .where('email', isEqualTo: normalizedEmail)
          .limit(5)
          .get();

      for (final doc in byEmail.docs) {
        final member = MemberModel.fromJson(doc.data(), doc.id);
        if (!_isClaimedByAnotherUser(member, uid)) {
          return member;
        }
      }
    }

    return null;
  }

  Future<void> linkMemberToUser(
    String messId,
    String memberId,
    String userId,
  ) async {
    await _db
        .collection('messes')
        .doc(messId)
        .collection('members')
        .doc(memberId)
        .update({'userId': userId});
  }

  Stream<List<MemberModel>> streamMembers(String messId) {
    return _db
        .collection('messes')
        .doc(messId)
        .collection('members')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => MemberModel.fromJson(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> updateMember(
    String messId,
    String memberId,
    Map<String, dynamic> data,
  ) async {
    await _db
        .collection('messes')
        .doc(messId)
        .collection('members')
        .doc(memberId)
        .update(data);
  }

  Future<void> setMemberActiveStatus(
    String messId,
    String memberId,
    bool isActive,
  ) async {
    await updateMember(messId, memberId, {'isActive': isActive});
  }
}
