import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../providers/attendance_provider.dart';

class AttendanceFilterRow extends ConsumerWidget {
  const AttendanceFilterRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final activeFilter = ref.watch(attendanceFilterProvider);
    final filters = ['All', 'Ate', 'Skip', 'Leave'];

    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = activeFilter == filter;

          return GestureDetector(
            onTap: () {
              ref.read(attendanceFilterProvider.notifier).state = filter;
            },
            child: Container(
              margin: const EdgeInsets.only(right: 10, top: 6, bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? colors.yellow : colors.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? colors.yellow : colors.cardBorder,
                ),
                boxShadow: colors.shadowSm,
              ),
              child: Text(
                filter,
                style: AppTextStyles.caption(
                  context,
                  color: isSelected ? colors.bg : colors.text2,
                ).copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          );
        },
      ),
    );
  }
}
