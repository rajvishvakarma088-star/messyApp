import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/mess_provider.dart';
import '../../../providers/member_provider.dart';
import '../../../providers/bill_provider.dart';
import '../../../providers/notification_provider.dart';
import '../../../models/bill_model.dart';
import '../widgets/bill_breakdown_list.dart';

class AllBillsScreen extends ConsumerStatefulWidget {
  const AllBillsScreen({super.key});

  @override
  ConsumerState<AllBillsScreen> createState() => _AllBillsScreenState();
}

class _AllBillsScreenState extends ConsumerState<AllBillsScreen> {
  late List<String> _months;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    // Generate last 6 months
    final now = DateTime.now();
    _months = List.generate(6, (index) {
      final date = DateTime(now.year, now.month - index, 1);
      return DateFormat('yyyy-MM').format(date);
    });
  }

  void _generateAllBills() async {
    final userProfile = ref.read(userProfileProvider).value;
    final members = ref.read(messMembersProvider).value ?? [];
    final selectedMonth = ref.read(selectedBillMonthProvider);

    if (userProfile == null || userProfile.messId.isEmpty) return;

    setState(() => _isGenerating = true);

    try {
      final billService = ref.read(billServiceProvider);
      final activeResidents = members
          .where((m) => m.isActive && m.role == 'member')
          .toList();

      for (var resident in activeResidents) {
        final bill = await billService.generateBill(
          userProfile.messId,
          resident.id,
          selectedMonth,
        );

        if (bill != null) {
          await ref
              .read(notificationServiceProvider)
              .notifyBillGenerated(
                memberId: bill.memberId,
                ownerId: userProfile.uid,
                messId: userProfile.messId,
                month: selectedMonth,
                amount: bill.totalAmount,
              );
        }
      }

      ref.invalidate(allBillsForMonthProvider);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Bills generated for ${activeResidents.length} members!',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Generation failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isGenerating = false);
    }
  }

  void _showBillDetails(BillModel bill) async {
    final colors = context.colors;
    final mess = ref.read(currentMessProvider).value;

    if (mess == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.bg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            top: 24,
            left: 24,
            right: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${bill.memberName} — Bill',
                style: AppTextStyles.headingMedium(context, color: colors.text),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: BillBreakdownList(bill: bill, mess: mess),
                ),
              ),
              const SizedBox(height: 20),
              if (bill.status != 'paid')
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        text: 'Mark Paid (Cash)',
                        backgroundColor: colors.green,
                        onPressed: () => _markPaid(bill, 'cash'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: AppButton(
                        text: 'Mark Paid (UPI)',
                        backgroundColor: colors.yellowDark,
                        onPressed: () => _markPaid(bill, 'upi'),
                      ),
                    ),
                  ],
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.greenLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'Bill Paid via ${bill.paymentMethod?.toUpperCase()} ✔',
                    style: TextStyle(
                      color: colors.greenDark,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _markPaid(BillModel bill, String method) async {
    final userProfile = ref.read(userProfileProvider).value;
    if (userProfile == null || userProfile.messId.isEmpty) return;

    try {
      final billService = ref.read(billServiceProvider);
      await billService.markBillPaid(
        userProfile.messId,
        bill.memberId,
        bill.month,
        method,
      );

      await ref
          .read(notificationServiceProvider)
          .notifyPaymentConfirmed(
            memberId: bill.memberId,
            ownerId: userProfile.uid,
            messId: userProfile.messId,
            month: bill.month,
            method: method,
            amount: bill.totalAmount,
          );

      ref.invalidate(allBillsForMonthProvider);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Bill marked as paid!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final selectedMonth = ref.watch(selectedBillMonthProvider);
    final billsAsync = ref.watch(allBillsForMonthProvider);

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        title: const Text('Member Ledger'),
        backgroundColor: colors.bg,
        foregroundColor: colors.text,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Horizontal picker for months
          SizedBox(
            height: 52,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _months.length,
              itemBuilder: (context, index) {
                final month = _months[index];
                final isSelected = month == selectedMonth;

                return GestureDetector(
                  onTap: () {
                    ref.read(selectedBillMonthProvider.notifier).state = month;
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 8, top: 6, bottom: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected ? colors.yellow : colors.card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected ? colors.yellow : colors.cardBorder,
                      ),
                      boxShadow: colors.shadowSm,
                    ),
                    child: Text(
                      DateFormat(
                        'MMM yyyy',
                      ).format(DateFormat('yyyy-MM').parse(month)),
                      style: AppTextStyles.caption(
                        context,
                        color: isSelected ? colors.bg : colors.text2,
                      ).copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                );
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: AppButton(
              text: 'Generate Bills for $selectedMonth',
              isLoading: _isGenerating,
              onPressed: _generateAllBills,
            ),
          ),

          const SizedBox(height: 12),
          Expanded(
            child: billsAsync.when(
              data: (billsList) {
                if (billsList.isEmpty) {
                  return const Center(
                    child: Text(
                      'No bills generated yet for this month. Click Generate above.',
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: billsList.length,
                  itemBuilder: (context, index) {
                    final bill = billsList[index];
                    final isPaid = bill.status == 'paid';
                    final badgeColor = isPaid ? colors.green : colors.red;

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      color: colors.card,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: colors.cardBorder),
                      ),
                      elevation: 0,
                      child: ListTile(
                        onTap: () => _showBillDetails(bill),
                        leading: CircleAvatar(
                          backgroundColor: colors.yellowLight,
                          child: Text(
                            bill.memberName.substring(0, 1).toUpperCase(),
                            style: TextStyle(
                              color: colors.yellowDark,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(
                          bill.memberName,
                          style: AppTextStyles.bodyLarge(
                            context,
                            color: colors.text,
                          ),
                        ),
                        subtitle: Text(
                          'Plan: ${bill.plan.toUpperCase()}  ·  Total: ₹${bill.totalAmount.toStringAsFixed(0)}',
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: badgeColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            bill.status.toUpperCase(),
                            style: AppTextStyles.caption(
                              context,
                              color: badgeColor,
                            ).copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) =>
                  Center(child: Text('Error loading bills: $err')),
            ),
          ),
        ],
      ),
    );
  }
}
