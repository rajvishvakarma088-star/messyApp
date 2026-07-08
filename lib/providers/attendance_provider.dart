import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/attendance_service.dart';
import '../models/attendance_record_model.dart';
import '../core/utils/date_utils.dart';
import 'auth_provider.dart';

final attendanceServiceProvider = Provider<AttendanceService>((ref) {
  return AttendanceService();
});

final selectedDateProvider = StateProvider<String>((ref) {
  return AppDateUtils.formatDateForDb(DateTime.now());
});

final attendanceFilterProvider = StateProvider<String>((ref) {
  return 'All';
});

final todayAttendanceProvider = StreamProvider<List<AttendanceRecordModel>>((
  ref,
) {
  final userProfile = ref.watch(userProfileProvider).value;
  if (userProfile == null || userProfile.messId.isEmpty) {
    return Stream.value([]);
  }

  final selectedDate = ref.watch(selectedDateProvider);
  final attendanceService = ref.watch(attendanceServiceProvider);
  return attendanceService.streamDayAttendance(
    userProfile.messId,
    selectedDate,
  );
});

// Stream provider for monthly calendar markings (keyed by YYYY-MM-DD string)
final memberMonthAttendanceProvider =
    StreamProvider.family<Map<String, AttendanceRecordModel>, String>((
      ref,
      monthStr,
    ) {
      final userProfile = ref.watch(userProfileProvider).value;
      final member = ref.watch(currentMemberProvider).value;
      if (userProfile == null || userProfile.messId.isEmpty || member == null) {
        return Stream.value({});
      }

      final attendanceService = ref.watch(attendanceServiceProvider);
      return attendanceService.streamMemberMonthAttendance(
        userProfile.messId,
        member.id,
        monthStr,
      );
    });
