import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../providers/mess_provider.dart';
import '../../../providers/bill_provider.dart';
import '../widgets/bill_hero_card.dart';
import '../widgets/bill_breakdown_list.dart';
import '../widgets/pay_action_row.dart';

class BillScreen extends ConsumerWidget {
  const BillScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;

    final messAsync = ref.watch(currentMessProvider);
    final liveBillAsync = ref.watch(liveMonthlyBillProvider);

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        title: const Text('My Bill Details'),
        backgroundColor: colors.bg,
        foregroundColor: colors.text,
        elevation: 0,
      ),
      body: messAsync.when(
        data: (mess) {
          if (mess == null) {
            return const Center(child: Text('Mess details not found.'));
          }

          return liveBillAsync.when(
            data: (bill) {
              if (bill == null) {
                return const Center(
                  child: Text(
                    'No attendance or leave logs found for calculation.',
                  ),
                );
              }

              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 8.0,
                      ),
                      child: BillHeroCard(bill: bill),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 8.0,
                      ),
                      child: BillBreakdownList(bill: bill, mess: mess),
                    ),
                    const SizedBox(height: 16),
                    PayActionRow(bill: bill, mess: mess),
                    const SizedBox(height: 32),
                  ],
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) =>
                Center(child: Text('Error computing bill: $err')),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) =>
            Center(child: Text('Error loading mess config: $err')),
      ),
    );
  }
}
