import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/menu_provider.dart';
import '../../../core/utils/date_utils.dart';
import '../widgets/menu_day_card.dart';

class MenuScreen extends ConsumerWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;

    final weeklyMenuAsync = ref.watch(weeklyMenuProvider);
    final userProfile = ref.watch(userProfileProvider).value;

    // Generate the 7 target dates surrounding today
    final dates = AppDateUtils.getRecentDatesRange(
      before: 2,
      after: 4,
    ).map((d) => AppDateUtils.formatDateForDb(d)).toList();

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        title: const Text('Weekly Menu'),
        backgroundColor: colors.bg,
        foregroundColor: colors.text,
        elevation: 0,
      ),
      body: weeklyMenuAsync.when(
        data: (menuList) {
          final menuMap = {for (var m in menuList) m.date: m};

          return ListView.builder(
            itemCount: dates.length,
            itemBuilder: (context, index) {
              final dateStr = dates[index];
              final menu = menuMap[dateStr];

              // Render the day card.
              // Note: We can implement interactive rating for today & past days.
              return MenuDayCard(
                dateStr: dateStr,
                menu: menu,
                // Mock user ratings values which they can tap to update
                morningRating: 0,
                eveningRating: 0,
                onRateMorning: (rating) async {
                  if (userProfile == null) return;
                  final menuService = ref.read(menuServiceProvider);
                  try {
                    await menuService.rateMeal(
                      messId: userProfile.messId,
                      date: dateStr,
                      memberId: userProfile.uid,
                      morningRating: rating,
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Morning meal rated successfully!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Failed: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
                onRateEvening: (rating) async {
                  if (userProfile == null) return;
                  final menuService = ref.read(menuServiceProvider);
                  try {
                    await menuService.rateMeal(
                      messId: userProfile.messId,
                      date: dateStr,
                      memberId: userProfile.uid,
                      eveningRating: rating,
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Evening meal rated successfully!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Failed: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error loading menu: $err')),
      ),
    );
  }
}
