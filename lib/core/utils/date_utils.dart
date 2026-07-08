import 'package:intl/intl.dart';

class AppDateUtils {
  static final DateFormat _dbDateFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _billMonthFormat = DateFormat('yyyy-MM');
  static final DateFormat _displayDateFormat = DateFormat('dd MMM yyyy');
  static final DateFormat _displayMonthFormat = DateFormat('MMMM yyyy');
  static final DateFormat _dayOfWeekFormat = DateFormat('EEE');
  static final DateFormat _dayOfMonthFormat = DateFormat('d');

  static String formatDateForDb(DateTime date) {
    return _dbDateFormat.format(date);
  }

  static String formatMonthForDb(DateTime date) {
    return _billMonthFormat.format(date);
  }

  static String formatDisplayDate(DateTime date) {
    return _displayDateFormat.format(date);
  }

  static String formatDisplayMonth(String yyyyMM) {
    try {
      final date = _billMonthFormat.parse(yyyyMM);
      return _displayMonthFormat.format(date);
    } catch (_) {
      return yyyyMM;
    }
  }

  static String formatDayOfWeek(DateTime date) {
    return _dayOfWeekFormat.format(date);
  }

  static String formatDayOfMonth(DateTime date) {
    return _dayOfMonthFormat.format(date);
  }

  static DateTime parseDbDate(String dateStr) {
    return _dbDateFormat.parse(dateStr);
  }

  static List<DateTime> getDaysInMonth(String yyyyMM) {
    final parts = yyyyMM.split('-');
    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final daysCount = DateTime(year, month + 1, 0).day;
    return List.generate(
      daysCount,
      (index) => DateTime(year, month, index + 1),
    );
  }

  static List<DateTime> getRecentDatesRange({int before = 14, int after = 7}) {
    final today = DateTime.now();
    final start = today.subtract(Duration(days: before));
    return List.generate(
      before + after + 1,
      (index) => start.add(Duration(days: index)),
    );
  }

  static int getDaysOverlap(String fromStr, String toStr, String monthStr) {
    try {
      final from = _dbDateFormat.parse(fromStr);
      final to = _dbDateFormat.parse(toStr);

      final monthParts = monthStr.split('-');
      final y = int.parse(monthParts[0]);
      final m = int.parse(monthParts[1]);

      final monthStart = DateTime(y, m, 1);
      final monthEnd = DateTime(y, m + 1, 0, 23, 59, 59);

      if (to.isBefore(monthStart) || from.isAfter(monthEnd)) {
        return 0;
      }

      final overlapStart = from.isBefore(monthStart) ? monthStart : from;
      final overlapEnd = to.isAfter(monthEnd) ? monthEnd : to;

      return overlapEnd.difference(overlapStart).inDays + 1;
    } catch (_) {
      return 0;
    }
  }
}
