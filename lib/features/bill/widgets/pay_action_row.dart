import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../models/bill_model.dart';
import '../../../models/mess_model.dart';

class PayActionRow extends StatelessWidget {
  final BillModel bill;
  final MessModel mess;

  const PayActionRow({super.key, required this.bill, required this.mess});

  void _payViaUpi(BuildContext context) async {
    if (mess.upiId.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('UPI ID is not configured for this mess.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final uri = Uri(
      scheme: 'upi',
      host: 'pay',
      queryParameters: {
        'pa': mess.upiId.trim(),
        'pn': mess.name,
        'am': bill.totalAmount.toStringAsFixed(2),
        'tn': 'GharKa Mess ${bill.month}',
        'cu': 'INR',
      },
    );

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Payment app opened. Owner will confirm receipt.'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Could not open UPI apps. Make sure BHIM, GPay, or PhonePe is installed.',
              ),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error launching payment: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _shareViaWhatsApp() async {
    final morningRate = mess.morningMealRate.toStringAsFixed(0);
    final eveningRate = mess.eveningMealRate.toStringAsFixed(0);

    final text =
        "*GharKa Bill — ${bill.month}*\n\n"
        "*${bill.memberName}*\n"
        "${mess.name}\n\n"
        "Morning Meals: ${bill.morningMealsAttended} × ₹$morningRate = ₹${bill.morningAmount.toStringAsFixed(0)}\n"
        "Evening Meals: ${bill.eveningMealsAttended} × ₹$eveningRate = ₹${bill.eveningAmount.toStringAsFixed(0)}\n"
        "Leave Deductions: −₹${bill.leaveSavings.toStringAsFixed(0)}\n"
        "Maintenance: ₹${bill.maintenanceCharge.toStringAsFixed(0)}\n\n"
        "*Total Due: ₹${bill.totalAmount.toStringAsFixed(2)}*\n\n"
        "Pay via UPI: ${mess.upiId}\n\n"
        "Powered by GharKa App 🍽️";

    await Share.share(text, subject: 'GharKa Mess Bill');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: 'Pay via UPI',
                  icon: const Icon(Icons.payment, size: 18),
                  onPressed: bill.totalAmount > 0 && bill.status != 'paid'
                      ? () => _payViaUpi(context)
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: _shareViaWhatsApp,
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: colors.greenLight,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: colors.green.withValues(alpha: 0.3)),
                  ),
                  alignment: Alignment.center,
                  child: Icon(Icons.share, color: colors.greenDark),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.cardBorder),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 16, color: colors.text3),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Cash payment bhi allowed — mess owner ko batao',
                    style: TextStyle(
                      fontSize: 11,
                      color: colors.text2,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
