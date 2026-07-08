import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/date_utils.dart';
import '../../../providers/attendance_provider.dart';

class DateScroller extends ConsumerStatefulWidget {
  const DateScroller({super.key});

  @override
  ConsumerState<DateScroller> createState() => _DateScrollerState();
}

class _DateScrollerState extends ConsumerState<DateScroller> {
  late List<DateTime> _dates;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // 14 days before, 7 days after
    _dates = AppDateUtils.getRecentDatesRange(before: 14, after: 7);

    // Auto-scroll to center on today
    WidgetsBinding.instance.addPostFrameOffsetCallback((_) {
      if (_scrollController.hasClients) {
        // Approximate calculation: scroll to 14th element
        _scrollController.animateTo(
          14 * 68.0 - MediaQuery.of(context).size.width / 2 + 34,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final selectedDateStr = ref.watch(selectedDateProvider);
    final todayStr = AppDateUtils.formatDateForDb(DateTime.now());

    return SizedBox(
      height: 76,
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _dates.length,
        itemBuilder: (context, index) {
          final date = _dates[index];
          final dateStr = AppDateUtils.formatDateForDb(date);
          final isSelected = dateStr == selectedDateStr;
          final isToday = dateStr == todayStr;

          return GestureDetector(
            onTap: () {
              ref.read(selectedDateProvider.notifier).state = dateStr;
            },
            child: Container(
              width: 56,
              margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected
                    ? colors.yellow
                    : (isToday
                          ? colors.yellowLight.withValues(alpha: 0.5)
                          : colors.card),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected
                      ? colors.yellow
                      : (isToday ? colors.yellow : colors.cardBorder),
                  width: isToday || isSelected ? 1.5 : 1.0,
                ),
                boxShadow: colors.shadowSm,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    AppDateUtils.formatDayOfWeek(date),
                    style: AppTextStyles.caption(
                      context,
                      color: isSelected ? colors.bg : colors.text3,
                    ).copyWith(fontWeight: FontWeight.bold, fontSize: 10),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppDateUtils.formatDayOfMonth(date),
                    style: AppTextStyles.headingSmall(
                      context,
                      color: isSelected ? colors.bg : colors.text,
                    ).copyWith(fontSize: 14),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

extension _PostFrameCallback on WidgetsBinding {
  void addPostFrameOffsetCallback(FrameCallback callback) {
    addPostFrameCallback(callback);
  }
}
