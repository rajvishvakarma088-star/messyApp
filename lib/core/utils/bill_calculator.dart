import '../../models/attendance_record_model.dart';
import '../../models/leave_model.dart';
import '../../models/mess_model.dart';
import '../../models/bill_model.dart';
import 'date_utils.dart';

class BillCalculator {
  static BillModel calculateBill({
    required List<AttendanceRecordModel> records,
    required List<LeaveModel> approvedLeaves,
    required MessModel mess,
    required String memberId,
    required String memberName,
    required String memberPlan,
    required String month, // "2025-05"
  }) {
    // 1. Count attended meals
    int morningMeals = 0;
    int eveningMeals = 0;

    for (var rec in records) {
      if (rec.morningStatus == 'ate') {
        morningMeals++;
      }
      if (rec.eveningStatus == 'ate') {
        eveningMeals++;
      }
    }

    double morningAmount = morningMeals * mess.morningMealRate;
    double eveningAmount = eveningMeals * mess.eveningMealRate;

    // 2. Calculate leave deductions (savings)
    double leaveSavings = 0.0;
    
    // Filter leaves that overlap with the selected month
    for (var leave in approvedLeaves) {
      if (leave.status != 'approved') continue;
      
      // Calculate how many days of this leave fall within the target month
      int overlapDays = AppDateUtils.getDaysOverlap(leave.fromDate, leave.toDate, month);
      if (overlapDays > 0) {
        double dailyRate = 0.0;
        if (leave.leaveType == 'both') {
          dailyRate = mess.morningMealRate + mess.eveningMealRate;
        } else if (leave.leaveType == 'morning') {
          dailyRate = mess.morningMealRate;
        } else if (leave.leaveType == 'evening') {
          dailyRate = mess.eveningMealRate;
        }
        leaveSavings += overlapDays * dailyRate;
      }
    }

    double planCost = memberPlan == 'half' ? mess.monthlyPlanHalf : mess.monthlyPlanFull;
    double maintenanceCharge = mess.maintenanceCharge;

    // Total = morningMeals*morningRate + eveningMeals*eveningRate - leaveSavings + maintenance
    double totalAmount = morningAmount + eveningAmount - leaveSavings + maintenanceCharge;
    if (totalAmount < 0) totalAmount = 0.0;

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
