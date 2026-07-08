import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../providers/attendance_provider.dart';
import '../../../providers/bill_provider.dart';
import '../../../core/utils/date_utils.dart';
import '../widgets/meal_calendar_tile.dart';
import '../../../models/attendance_record_model.dart';

class MyAttendanceScreen extends ConsumerStatefulWidget {
  const MyAttendanceScreen({super.key});

  @override
  ConsumerState<MyAttendanceScreen> createState() => _MyAttendanceScreenState();
}

class _MyAttendanceScreenState extends ConsumerState<MyAttendanceScreen> {
  late DateTime _currentMonth;

  @override
  void initState() {
    super.initState();
    _currentMonth = DateTime.now();
  }

  void _changeMonth(int offset) {
    setState(() {
      _currentMonth = DateTime(
        _currentMonth.year,
        _currentMonth.month + offset,
        1,
      );
    });
    // Sync with the bill month provider
    final monthStr = AppDateUtils.formatMonthForDb(_currentMonth);
    ref.read(selectedBillMonthProvider.notifier).state = monthStr;
  }

  void _showDayDetails(DateTime date, AttendanceRecordModel? record) {
    final colors = context.colors;
    final dateStr = AppDateUtils.formatDisplayDate(date);

    showModalBottomSheet(
      context: context,
      backgroundColor: colors.bg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dateStr,
                style: AppTextStyles.headingMedium(context, color: colors.text),
              ),
              const SizedBox(height: 16),
              _buildDetailRow(
                context,
                '🌅 Morning Meal',
                record?.morningStatus ?? 'pending',
              ),
              const Divider(height: 24),
              _buildDetailRow(
                context,
                '🌙 Evening Meal',
                record?.eveningStatus ?? 'pending',
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(BuildContext context, String mealName, String status) {
    final colors = context.colors;
    Color statusColor = colors.text3;
    String displayStatus = 'Not Marked';

    if (status == 'ate') {
      statusColor = colors.green;
      displayStatus = 'Ate Meal ✔';
    } else if (status == 'skip') {
      statusColor = colors.red;
      displayStatus = 'Skipped ✗';
    } else if (status == 'leave') {
      statusColor = colors.orange;
      displayStatus = 'On Approved Leave 🏖️';
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          mealName,
          style: AppTextStyles.bodyLarge(context, color: colors.text),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            displayStatus,
            style: AppTextStyles.caption(
              context,
              color: statusColor,
            ).copyWith(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final monthStr = AppDateUtils.formatMonthForDb(_currentMonth);

    // Fetch month attendance records
    final attendanceAsync = ref.watch(memberMonthAttendanceProvider(monthStr));

    // Get all calendar days in selected month
    final days = AppDateUtils.getDaysInMonth(monthStr);

    // Calculate Mon-Sun columns alignment (First day offset)
    final firstDayOfWeek = days.first.weekday; // 1 = Monday, 7 = Sunday
    final emptySpaces = firstDayOfWeek - 1;

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        title: const Text('My Calendar'),
        backgroundColor: colors.bg,
        foregroundColor: colors.text,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Month picker header
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 12.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: Icon(Icons.chevron_left, color: colors.text),
                  onPressed: () => _changeMonth(-1),
                ),
                Text(
                  AppDateUtils.formatDisplayMonth(monthStr),
                  style: AppTextStyles.headingMedium(
                    context,
                    color: colors.text,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.chevron_right, color: colors.text),
                  onPressed: () => _changeMonth(1),
                ),
              ],
            ),
          ),

          // Weekdays label row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: ['M', 'T', 'W', 'T', 'F', 'S', 'S'].map((day) {
                return Expanded(
                  child: Text(
                    day,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.caption(
                      context,
                      color: colors.text3,
                    ).copyWith(fontWeight: FontWeight.bold),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),

          // Calendar Grid
          Expanded(
            child: attendanceAsync.when(
              data: (recordsMap) {
                int totalAte = 0;
                int leavesCount = 0;
                for (var rec in recordsMap.values) {
                  if (rec.morningStatus == 'ate') totalAte++;
                  if (rec.eveningStatus == 'ate') totalAte++;
                  if (rec.morningStatus == 'leave') leavesCount++;
                  if (rec.eveningStatus == 'leave') leavesCount++;
                }

                return Column(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12.0),
                        child: GridView.builder(
                          itemCount: days.length + emptySpaces,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 7,
                                childAspectRatio: 1,
                              ),
                          itemBuilder: (context, index) {
                            if (index < emptySpaces) {
                              return const SizedBox.shrink();
                            }
                            final date = days[index - emptySpaces];
                            final dateStr = AppDateUtils.formatDateForDb(date);
                            final record = recordsMap[dateStr];

                            return MealCalendarTile(
                              date: date,
                              record: record,
                              onTap: () => _showDayDetails(date, record),
                            );
                          },
                        ),
                      ),
                    ),

                    // Summaries Panel
                    Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: colors.card,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: colors.cardBorder),
                        boxShadow: colors.shadowSm,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildSummaryItem(
                            context,
                            '$totalAte Meals',
                            'Ate Count',
                            colors.green,
                          ),
                          _buildSummaryItem(
                            context,
                            '${leavesCount ~/ 2} Days',
                            'Leaves Approved',
                            colors.orange,
                          ),
                          _buildSummaryItem(
                            context,
                            '${days.length} Days',
                            'Total Month',
                            colors.text2,
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) =>
                  Center(child: Text('Error loading calendar: $err')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(
    BuildContext context,
    String value,
    String label,
    Color color,
  ) {
    final colors = context.colors;
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.headingSmall(
            context,
            color: color,
          ).copyWith(fontSize: 16),
        ),
        const SizedBox(height: 2),
        Text(label, style: AppTextStyles.caption(context, color: colors.text3)),
      ],
    );
  }
}
