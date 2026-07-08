import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/member_service.dart';
import '../models/member_model.dart';
import 'auth_provider.dart';

final memberServiceProvider = Provider<MemberService>((ref) {
  return MemberService();
});

final messMembersProvider = StreamProvider<List<MemberModel>>((ref) {
  final userProfile = ref.watch(userProfileProvider).value;
  if (userProfile == null || userProfile.messId.isEmpty) {
    return Stream.value([]);
  }

  final memberService = ref.watch(memberServiceProvider);
  return memberService.streamMembers(userProfile.messId);
});
