import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class PaymentService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<bool> processSimulatedPayment({
    required String messId,
    required String memberId,
    required String month,
    required double amount,
    required String paymentMethod, // "card" | "netbanking" | "upi"
  }) async {
    try {
      // Simulate gateway network authorization delay
      await Future.delayed(const Duration(milliseconds: 1800));

      // Generate a mock Razorpay payment ID (e.g., pay_Hl8192Kas9)
      final transactionId = 'pay_${DateTime.now().millisecondsSinceEpoch.toRadixString(36).toUpperCase()}';

      // Update the bill record in Firestore
      await _db
          .collection('messes')
          .doc(messId)
          .collection('bills')
          .doc(month)
          .collection('records')
          .doc(memberId)
          .update({
        'status': 'paid',
        'paidAt': FieldValue.serverTimestamp(),
        'paymentMethod': 'online',
        'transactionId': transactionId,
        'gateway': 'razorpay',
      });

      debugPrint('Payment verified: $transactionId for ₹$amount via $paymentMethod');
      return true;
    } catch (e, st) {
      debugPrint('Error processing simulated payment: $e\n$st');
      return false;
    }
  }
}
