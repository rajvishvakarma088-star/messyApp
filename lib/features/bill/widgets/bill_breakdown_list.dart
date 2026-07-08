import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../models/bill_model.dart';
import '../../../models/mess_model.dart';

class BillBreakdownList extends StatelessWidget {
  final BillModel bill;
  final MessModel mess;

  const BillBreakdownList({super.key, required this.bill, required this.mess});

  Widget _buildRow(
    BuildContext context, {
    required String label,
    required String subtitle,
    required String amount,
    bool isSavings = false,
    bool isTotal = false,
  }) {
    final colors = context.colors;
    final valueStyle = isTotal
        ? AppTextStyles.headingMedium(context, color: colors.blue)
        : AppTextStyles.bodyLarge(
            context,
            color: isSavings ? colors.green : colors.text,
          );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: isTotal
                      ? AppTextStyles.headingSmall(context, color: colors.text)
                      : AppTextStyles.bodyLarge(context, color: colors.text),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTextStyles.caption(context, color: colors.text3),
                  ),
                ],
              ],
            ),
          ),
          Text(isSavings ? '-$amount' : amount, style: valueStyle),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.cardBorder),
        boxShadow: colors.shadowSm,
      ),
      child: Column(
        children: [
          _buildRow(
            context,
            label: 'Morning Meals',
            subtitle:
                '${bill.morningMealsAttended} meals × ₹${mess.morningMealRate.toStringAsFixed(0)}',
            amount: '₹${bill.morningAmount.toStringAsFixed(2)}',
          ),
          const Divider(height: 1),
          _buildRow(
            context,
            label: 'Evening Meals',
            subtitle:
                '${bill.eveningMealsAttended} meals × ₹${mess.eveningMealRate.toStringAsFixed(0)}',
            amount: '₹${bill.eveningAmount.toStringAsFixed(2)}',
          ),
          const Divider(height: 1),
          _buildRow(
            context,
            label: 'Leave Savings',
            subtitle: 'Approved leave adjustments',
            amount: '₹${bill.leaveSavings.toStringAsFixed(2)}',
            isSavings: true,
          ),
          const Divider(height: 1),
          _buildRow(
            context,
            label: 'Maintenance Charge',
            subtitle: 'Fixed PG mess charge',
            amount: '₹${bill.maintenanceCharge.toStringAsFixed(2)}',
          ),
          const Divider(height: 16),
          _buildRow(
            context,
            label: 'Total Due',
            subtitle: 'Amount to be paid',
            amount: '₹${bill.totalAmount.toStringAsFixed(2)}',
            isTotal: true,
          ),
        ],
      ),
    );
  }
}
