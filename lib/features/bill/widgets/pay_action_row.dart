import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../models/bill_model.dart';
import '../../../models/mess_model.dart';
import '../../../services/bill_service.dart';
import '../../../services/report_service.dart';
import '../../../providers/attendance_provider.dart';
import '../screens/online_payment_sheet.dart';

class PayActionRow extends ConsumerWidget {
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
          _showUtrInputDialog(context);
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

  void _showUtrInputDialog(BuildContext context) {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final colors = context.colors;
        return AlertDialog(
          backgroundColor: colors.bg,
          surfaceTintColor: Colors.transparent,
          title: Text(
            'Enter UPI UTR / Ref No.',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: colors.text,
            ),
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Once payment is completed, enter the 12-digit transaction ID (UTR) to notify the owner for confirmation.',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: colors.text2,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  style: GoogleFonts.plusJakartaSans(color: colors.text),
                  maxLength: 12,
                  decoration: InputDecoration(
                    hintText: 'e.g. 123456789012',
                    hintStyle: GoogleFonts.plusJakartaSans(color: colors.text3),
                    filled: true,
                    fillColor: colors.card,
                    counterStyle: TextStyle(color: colors.text3),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: colors.cardBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: colors.yellow, width: 1.5),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Colors.red, width: 1.5),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Colors.red, width: 1.5),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().length != 12) {
                      return 'Enter a valid 12-digit UTR number';
                    }
                    if (int.tryParse(value) == null) {
                      return 'Enter numbers only';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Cancel',
                style: GoogleFonts.plusJakartaSans(
                  color: colors.text3,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  final utr = controller.text.trim();
                  final billService = BillService();
                  await billService.submitUtrNumber(
                    mess.id,
                    bill.memberId,
                    bill.month,
                    utr,
                  );
                  if (dialogContext.mounted) {
                    Navigator.pop(dialogContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('UTR submitted! Awaiting owner confirmation.'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.yellow,
                foregroundColor: Colors.black,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Submit',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _payOnline(BuildContext context) async {
    final success = await OnlinePaymentSheet.show(
      context,
      bill: bill,
      mess: mess,
    );

    if (success == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment processed and reconciled successfully!'),
          backgroundColor: Colors.green,
        ),
      );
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
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;

    final hasSubmittedUtr = bill.status == 'pending_verification';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        children: [
          if (bill.totalAmount > 0 && bill.status != 'paid' && !hasSubmittedUtr) ...[
            AppButton(
              text: 'Pay via Online Gateway (Razorpay)',
              icon: const Icon(Icons.payment, size: 18),
              backgroundColor: const Color(0xFF0B69FF),
              textColor: Colors.white,
              onPressed: () => _payOnline(context),
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: hasSubmittedUtr 
                      ? 'UTR Submitted (Pending Verification)' 
                      : 'Pay via UPI Direct',
                  icon: Icon(hasSubmittedUtr ? Icons.hourglass_empty : Icons.flash_on, size: 18),
                  onPressed: bill.totalAmount > 0 && bill.status != 'paid' && !hasSubmittedUtr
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
                  child: const Icon(Icons.share, color: Colors.green),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppButton(
            text: 'Download PDF Statement',
            icon: const Icon(Icons.picture_as_pdf, size: 18),
            backgroundColor: colors.cardBorder,
            textColor: colors.text,
            onPressed: () async {
              final attendanceMap = ref.read(memberMonthAttendanceProvider(bill.month)).value ?? {};
              final attendanceList = attendanceMap.values.toList();
              
              final reportService = ReportService();
              await reportService.generateAndShareReport(
                mess: mess,
                memberName: bill.memberName,
                memberPlan: bill.plan,
                month: bill.month,
                attendance: attendanceList,
                bill: bill,
              );
            },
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
                    hasSubmittedUtr 
                        ? 'Verification request has been sent. Owner will approve shortly.'
                        : 'Cash payment bhi allowed — mess owner ko batao',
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
