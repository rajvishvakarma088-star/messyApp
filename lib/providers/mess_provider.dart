import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/mess_service.dart';
import '../models/mess_model.dart';
import 'auth_provider.dart';

final messServiceProvider = Provider<MessService>((ref) {
  return MessService();
});

final currentMessProvider = FutureProvider<MessModel?>((ref) async {
  final userProfile = ref.watch(userProfileProvider).value;
  if (userProfile == null || userProfile.messId.isEmpty) return null;
  
  final messService = ref.watch(messServiceProvider);
  return await messService.getMess(userProfile.messId);
});
