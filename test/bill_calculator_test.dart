import 'package:flutter_test/flutter_test.dart';
import 'package:gharka_mess/core/utils/bill_calculator.dart';
import 'package:gharka_mess/models/attendance_record_model.dart';
import 'package:gharka_mess/models/leave_model.dart';
import 'package:gharka_mess/models/mess_model.dart';

void main() {
  group('BillCalculator', () {
    final mess = MessModel(
      id: 'mess_1',
      name: 'Test Mess',
      address: 'Test Address',
      ownerId: 'owner_1',
      ownerPhone: '9999999999',
      upiId: 'owner@upi',
      monthlyPlanFull: 2800,
      monthlyPlanHalf: 1600,
      morningMealRate: 50,
      eveningMealRate: 50,
      maintenanceCharge: 100,
      maxLeavesPerMonth: 10,
      createdAt: DateTime(2026, 7, 1),
    );

    AttendanceRecordModel record({
      required int day,
      String morning = 'ate',
      String evening = 'ate',
    }) {
      return AttendanceRecordModel(
        memberId: 'member_1',
        memberName: 'Resident',
        morningStatus: morning,
        eveningStatus: evening,
        markedAt: DateTime(2026, 7, day),
        markedBy: 'owner_1',
      );
    }

    LeaveModel leave({
      required String fromDate,
      required String toDate,
      String leaveType = 'both',
    }) {
      return LeaveModel(
        id: 'leave_1',
        memberId: 'member_1',
        memberName: 'Resident',
        fromDate: fromDate,
        toDate: toDate,
        leaveType: leaveType,
        reason: 'Travel',
        status: 'approved',
        appliedAt: DateTime(2026, 7, 1),
        daysCount: 2,
      );
    }

    test('caps meal charges at the full monthly plan', () {
      final bill = BillCalculator.calculateBill(
        records: List.generate(30, (index) => record(day: index + 1)),
        approvedLeaves: const [],
        mess: mess,
        memberId: 'member_1',
        memberName: 'Resident',
        memberPlan: 'full',
        month: '2026-07',
      );

      expect(bill.morningMealsAttended, 30);
      expect(bill.eveningMealsAttended, 30);
      expect(bill.morningAmount, 1500);
      expect(bill.eveningAmount, 1500);
      expect(bill.leaveSavings, 0);
      expect(bill.totalAmount, 2900);
    });

    test(
      'uses approved leave as a plan adjustment without double deduction',
      () {
        final bill = BillCalculator.calculateBill(
          records: List.generate(26, (index) => record(day: index + 1)),
          approvedLeaves: [leave(fromDate: '2026-07-27', toDate: '2026-07-28')],
          mess: mess,
          memberId: 'member_1',
          memberName: 'Resident',
          memberPlan: 'full',
          month: '2026-07',
        );

        expect(bill.morningMealsAttended, 26);
        expect(bill.eveningMealsAttended, 26);
        expect(bill.morningAmount + bill.eveningAmount, 2600);
        expect(bill.leaveSavings, 200);
        expect(bill.totalAmount, 2700);
      },
    );

    test('counts single-meal leaves with the correct meal rate', () {
      final bill = BillCalculator.calculateBill(
        records: List.generate(30, (index) {
          if (index == 0) {
            return record(day: 1, morning: 'leave');
          }
          return record(day: index + 1);
        }),
        approvedLeaves: [
          leave(
            fromDate: '2026-07-01',
            toDate: '2026-07-01',
            leaveType: 'morning',
          ),
        ],
        mess: mess,
        memberId: 'member_1',
        memberName: 'Resident',
        memberPlan: 'full',
        month: '2026-07',
      );

      expect(bill.morningMealsAttended, 29);
      expect(bill.eveningMealsAttended, 30);
      expect(bill.leaveSavings, 50);
      expect(bill.totalAmount, 2850);
    });
  });
}
