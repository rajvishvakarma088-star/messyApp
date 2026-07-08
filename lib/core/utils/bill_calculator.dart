import '../../models/attendance_record_model.dart';
import '../../models/leave_model.dart';
import '../../models/mess_model.dart';
import '../../models/bill_model.dart';
import 'date_utils.dart';

class BillCalculator {
  static const String statusAte = 'ate';
  static const String leaveBoth = 'both';
  static const String leaveMorning = 'morning';
  static const String leaveEvening = 'evening';

  static BillModel calculateBill({
    required List<AttendanceRecordModel> records,
    required List<LeaveModel> approvedLeaves,
    required MessModel mess,
    required String memberId,
    required String memberName,
    required String memberPlan,
    required String month, // "2025-05"
  }) {
    // 1. Count explicitly attended meals.
    int morningMeals = 0;
    int eveningMeals = 0;

    for (var rec in records) {
      if (rec.morningStatus == statusAte) {
        morningMeals++;
      }
      if (rec.eveningStatus == statusAte) {
        eveningMeals++;
      }
    }

    final morningAmount = morningMeals * mess.morningMealRate;
    final eveningAmount = eveningMeals * mess.eveningMealRate;
    final attendanceAmount = morningAmount + eveningAmount;

    // 2. Calculate approved leave value for the selected month.
    double leaveSavings = 0.0;

    for (var leave in approvedLeaves) {
      if (leave.status != 'approved') continue;

      final overlapDays = AppDateUtils.getDaysOverlap(
        leave.fromDate,
        leave.toDate,
        month,
      );

      if (overlapDays > 0) {
        double dailyRate = 0.0;
        if (leave.leaveType == leaveBoth) {
          dailyRate = mess.morningMealRate + mess.eveningMealRate;
        } else if (leave.leaveType == leaveMorning) {
          dailyRate = mess.morningMealRate;
        } else if (leave.leaveType == leaveEvening) {
          dailyRate = mess.eveningMealRate;
        }
        leaveSavings += overlapDays * dailyRate;
      }
    }

    final planCost = memberPlan == 'half'
        ? mess.monthlyPlanHalf
        : mess.monthlyPlanFull;
    final adjustedPlanCost = (planCost - leaveSavings)
        .clamp(0.0, planCost)
        .toDouble();
    final maintenanceCharge = mess.maintenanceCharge;

    // The bill charges explicit attendance usage, but never above the member's
    // monthly plan after approved leave deductions.
    final mealCharge =
        (planCost > 0
                ? attendanceAmount.clamp(0.0, adjustedPlanCost)
                : attendanceAmount)
            .toDouble();

    final totalAmount = (mealCharge + maintenanceCharge)
        .clamp(0.0, double.infinity)
        .toDouble();

    return BillModel(
      memberId: memberId,
      memberName: memberName,
      month: month,
      plan: memberPlan,
      planCost: planCost,
      morningMealsAttended: morningMeals,
      eveningMealsAttended: eveningMeals,
      morningAmount: morningAmount,
      eveningAmount: eveningAmount,
      leaveSavings: leaveSavings,
      maintenanceCharge: maintenanceCharge,
      totalAmount: totalAmount,
      status: 'due',
      paidAt: null,
      paymentMethod: null,
    );
  }
}
