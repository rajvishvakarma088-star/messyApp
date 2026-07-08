import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/bill_model.dart';
import '../../../models/mess_model.dart';
import '../../../services/payment_service.dart';

class OnlinePaymentSheet extends StatefulWidget {
  final BillModel bill;
  final MessModel mess;

  const OnlinePaymentSheet({
    super.key,
    required this.bill,
    required this.mess,
  });

  static Future<bool?> show(
    BuildContext context, {
    required BillModel bill,
    required MessModel mess,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (context) => OnlinePaymentSheet(bill: bill, mess: mess),
    );
  }

  @override
  State<OnlinePaymentSheet> createState() => _OnlinePaymentSheetState();
}

class _OnlinePaymentSheetState extends State<OnlinePaymentSheet> {
  String _selectedMethod = 'upi'; // 'upi' | 'card' | 'netbanking'
  bool _isProcessing = false;
  bool _isSuccess = false;

  final _cardNoController = TextEditingController();
  final _cardExpiryController = TextEditingController();
  final _cardCvvController = TextEditingController();

  final List<Map<String, String>> _banks = [
    {'name': 'SBI', 'code': 'sbi', 'logo': '🏦'},
    {'name': 'HDFC', 'code': 'hdfc', 'logo': '🏢'},
    {'name': 'ICICI', 'code': 'icici', 'logo': '🏛️'},
    {'name': 'Axis', 'code': 'axis', 'logo': '🏬'},
  ];
  String _selectedBank = 'sbi';

  @override
  void dispose() {
    _cardNoController.dispose();
    _cardExpiryController.dispose();
    _cardCvvController.dispose();
    super.dispose();
  }

  void _startPayment() async {
    setState(() {
      _isProcessing = true;
    });

    final paymentService = PaymentService();
    final success = await paymentService.processSimulatedPayment(
      messId: widget.mess.id,
      memberId: widget.bill.memberId,
      month: widget.bill.month,
      amount: widget.bill.totalAmount,
      paymentMethod: _selectedMethod,
    );

    if (success) {
      setState(() {
        _isProcessing = false;
        _isSuccess = true;
      });
      await Future.delayed(const Duration(milliseconds: 1600));
      if (mounted) {
        Navigator.pop(context, true);
      }
    } else {
      setState(() {
        _isProcessing = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Payment failed. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    if (_isSuccess) {
      return _buildSuccessScreen(colors);
    }

    if (_isProcessing) {
      return _buildProcessingScreen(colors);
    }

    return Container(
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Razorpay branding Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: const BoxDecoration(
              color: Color(0xFF0F172A), // Slate 900 for dark header
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'GharKa',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0B69FF),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'RAZORPAY',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 8,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Safe & Secure payment gateway',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        color: Colors.white60,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '₹${widget.bill.totalAmount.toStringAsFixed(2)}',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      widget.bill.month,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        color: Colors.white60,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Methods Navigation tabs
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            child: Row(
              children: [
                _buildMethodTab('upi', '⚡ UPI', colors),
                const SizedBox(width: 8),
                _buildMethodTab('card', '💳 Card', colors),
                const SizedBox(width: 8),
                _buildMethodTab('netbanking', '🏦 Net Banking', colors),
              ],
            ),
          ),

          const Divider(height: 1),

          // Selected Method body
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: _buildMethodBody(colors),
          ),

          // Action Button
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: ElevatedButton(
              onPressed: _startPayment,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0B69FF), // Razorpay Blue
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Text(
                'Pay ₹${widget.bill.totalAmount.toStringAsFixed(2)}',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildMethodTab(String method, String label, AppColorsExtension colors) {
    final isSelected = _selectedMethod == method;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedMethod = method),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF0B69FF).withValues(alpha: 0.1) : colors.card,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? const Color(0xFF0B69FF) : colors.cardBorder,
              width: 1.5,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: isSelected ? const Color(0xFF0B69FF) : colors.text2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMethodBody(AppColorsExtension colors) {
    if (_selectedMethod == 'card') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTextField(
            controller: _cardNoController,
            label: 'Card Number',
            hint: '4312 9012 3456 7890',
            icon: Icons.credit_card,
            colors: colors,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _cardExpiryController,
                  label: 'Expiry Date',
                  hint: 'MM/YY',
                  colors: colors,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildTextField(
                  controller: _cardCvvController,
                  label: 'CVV',
                  hint: '123',
                  obscure: true,
                  colors: colors,
                ),
              ),
            ],
          ),
        ],
      );
    }

    if (_selectedMethod == 'netbanking') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select your Bank',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: colors.text2,
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _banks.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2.2,
            ),
            itemBuilder: (context, index) {
              final bank = _banks[index];
              final isSelected = _selectedBank == bank['code'];
              return GestureDetector(
                onTap: () => setState(() => _selectedBank = bank['code']!),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF0B69FF).withValues(alpha: 0.1) : colors.card,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? const Color(0xFF0B69FF) : colors.cardBorder,
                      width: 1.5,
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      Text(
                        bank['logo']!,
                        style: const TextStyle(fontSize: 20),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        bank['name']!,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: colors.text,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      );
    }

    // Default: UPI
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select UPI App',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: colors.text2,
          ),
        ),
        const SizedBox(height: 12),
        _buildUpiItem('Google Pay', '⚡ GPay app auto-launch', colors),
        const SizedBox(height: 10),
        _buildUpiItem('PhonePe', '⚡ PhonePe app auto-launch', colors),
        const SizedBox(height: 10),
        _buildUpiItem('Paytm UPI', '⚡ Paytm app auto-launch', colors),
      ],
    );
  }

  Widget _buildUpiItem(String title, String subtitle, AppColorsExtension colors) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFF0F172A),
                radius: 16,
                child: Text('📱', style: TextStyle(fontSize: 14)),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: colors.text,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      color: colors.text3,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    IconData? icon,
    bool obscure = false,
    required AppColorsExtension colors,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: colors.text2,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscure,
          style: GoogleFonts.plusJakartaSans(fontSize: 14, color: colors.text),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.plusJakartaSans(fontSize: 13, color: colors.text3),
            prefixIcon: icon != null ? Icon(icon, size: 18, color: colors.text3) : null,
            filled: true,
            fillColor: colors.card,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: colors.cardBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF0B69FF), width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProcessingScreen(AppColorsExtension colors) {
    return Container(
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(
              strokeWidth: 3.5,
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0B69FF)),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Authorizing Payment...',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Processing security handshake. Do not press back or close the app.',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              color: colors.text3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessScreen(AppColorsExtension colors) {
    return Container(
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: Color(0xFF10B981),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.check_circle_outline_rounded,
              color: Colors.white,
              size: 44,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Payment Successful! 🎉',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Receipt verified and bill marked as PAID.',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: colors.greenDark,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.cardBorder),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Amount Paid:',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: colors.text2,
                  ),
                ),
                Text(
                  '₹${widget.bill.totalAmount.toStringAsFixed(2)}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: colors.text,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
