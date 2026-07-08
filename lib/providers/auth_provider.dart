import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';
import '../models/member_model.dart';
import '../services/member_service.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

final authStateProvider = StreamProvider((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

final userProfileProvider = FutureProvider<UserModel?>((ref) async {
  final authState = ref.watch(authStateProvider).value;
  if (authState == null) return null;

  final authService = ref.watch(authServiceProvider);
  return await authService.getUserProfile(authState.uid);
});

// Stream or future provider for the user's active membership status in their mess
final currentMemberProvider = FutureProvider<MemberModel?>((ref) async {
  final userProfile = ref.watch(userProfileProvider).value;
  if (userProfile == null || userProfile.messId.isEmpty) return null;

  final memberService = MemberService();
  return await memberService.getMemberForUser(
    messId: userProfile.messId,
    uid: userProfile.uid,
    linkedMemberId: userProfile.memberId,
    phone: userProfile.phone,
    email: userProfile.email,
  );
});
