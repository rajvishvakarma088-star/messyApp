import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/menu_service.dart';
import '../models/menu_model.dart';
import '../core/utils/date_utils.dart';
import 'auth_provider.dart';

final menuServiceProvider = Provider<MenuService>((ref) {
  return MenuService();
});

final todayMenuProvider = StreamProvider<MenuModel?>((ref) {
  final userProfile = ref.watch(userProfileProvider).value;
  if (userProfile == null || userProfile.messId.isEmpty) {
    return Stream.value(null);
  }

  final todayStr = AppDateUtils.formatDateForDb(DateTime.now());
  return ref
      .watch(menuServiceProvider)
      .streamMenuForDate(userProfile.messId, todayStr);
});

final weeklyMenuProvider = StreamProvider<List<MenuModel>>((ref) {
  final userProfile = ref.watch(userProfileProvider).value;
  if (userProfile == null || userProfile.messId.isEmpty) {
    return Stream.value([]);
  }

  // Get range: 2 days before, today, 4 days after
  final dates = AppDateUtils.getRecentDatesRange(
    before: 2,
    after: 4,
  ).map((d) => AppDateUtils.formatDateForDb(d)).toList();

  return ref
      .watch(menuServiceProvider)
      .streamWeeklyMenu(userProfile.messId, dates);
});
