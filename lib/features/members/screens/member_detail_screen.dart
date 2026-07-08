import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/member_provider.dart';
import '../../../providers/mess_provider.dart';
import '../../../services/member_service.dart';
import '../../../services/report_service.dart';
import '../../../models/member_model.dart';
import '../../../models/leave_model.dart';
import '../../../models/attendance_record_model.dart';
import '../../../models/bill_model.dart';
import '../../../core/utils/date_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MemberDetailScreen extends ConsumerStatefulWidget {
  final String memberId;

  const MemberDetailScreen({super.key, required this.memberId});

  @override
  ConsumerState<MemberDetailScreen> createState() => _MemberDetailScreenState();
}

class _MemberDetailScreenState extends ConsumerState<MemberDetailScreen> {
  bool _isLoading = false;

  void _toggleActiveStatus(MemberModel member, String messId) async {
    setState(() => _isLoading = true);
    final memberService = MemberService();
    try {
      await memberService.setMemberActiveStatus(
        messId,
        member.id,
        !member.isActive,
      );
      ref.invalidate(messMembersProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _changePlan(MemberModel member, String messId, String newPlan) async {
    setState(() => _isLoading = true);
    final memberService = MemberService();
    try {
      await memberService.updateMember(messId, member.id, {'plan': newPlan});
      ref.invalidate(messMembersProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Plan updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _exportPdfReport(MemberModel member, String messId) async {
    setState(() => _isLoading = true);
    try {
      final month = AppDateUtils.formatMonthForDb(DateTime.now());
      
      final mess = ref.read(currentMessProvider).value;
      if (mess == null) throw 'Mess configurations not loaded.';

      final attendanceSnap = await FirebaseFirestore.instance
          .collection('messes')
          .doc(messId)
          .collection('attendance_records')
          .where('memberId', isEqualTo: member.id)
          .where('month', isEqualTo: month)
          .get();

      final List<AttendanceRecordModel> attendanceList = attendanceSnap.docs
          .map((doc) => AttendanceRecordModel.fromJson(doc.data(), doc.id))
          .toList();

      final billDoc = await FirebaseFirestore.instance
          .collection('messes')
          .doc(messId)
          .collection('bills')
          .doc(month)
          .collection('records')
          .doc(member.id)
          .get();

      BillModel? bill;
      if (billDoc.exists && billDoc.data() != null) {
        bill = BillModel.fromJson(billDoc.data()!, billDoc.id);
      }

      final reportService = ReportService();
      await reportService.generateAndShareReport(
        mess: mess,
        memberName: member.name,
        memberPlan: member.plan,
        month: month,
        attendance: attendanceList,
        bill: bill,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to generate report: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final userProfile = ref.watch(userProfileProvider).value;
    final membersAsync = ref.watch(messMembersProvider);

    if (userProfile == null || userProfile.messId.isEmpty) {
      return const Scaffold(body: Center(child: Text('Owner session invalid')));
    }

    final messId = userProfile.messId;

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        title: const Text('Resident Details'),
        backgroundColor: colors.bg,
        foregroundColor: colors.text,
        elevation: 0,
      ),
      body: membersAsync.when(
        data: (membersList) {
          final member = membersList.firstWhere(
            (m) => m.id == widget.memberId,
            orElse: () => MemberModel(
              id: '',
              name: 'Not Found',
              phone: '',
              email: '',
              plan: 'full',
              joinDate: DateTime.now(),
              isActive: false,
              role: 'member',
            ),
          );

          if (member.id.isEmpty) {
            return const Center(child: Text('Resident not found.'));
          }

          final planLabel = member.plan == 'half' ? 'Half Thali' : 'Full Thali';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Profile Box
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: colors.card,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: colors.cardBorder),
                    boxShadow: colors.shadowSm,
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: colors.yellowLight,
                        child: Text(
                          member.name.substring(0, 1).toUpperCase(),
                          style: TextStyle(
                            color: colors.yellowDark,
                            fontWeight: FontWeight.bold,
                            fontSize: 22,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              member.name,
                              style: AppTextStyles.headingMedium(
                                context,
                                color: colors.text,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              member.phone,
                              style: AppTextStyles.bodyMedium(
                                context,
                                color: colors.text2,
                              ),
                            ),
                            if (member.email.isNotEmpty)
                              Text(
                                member.email,
                                style: AppTextStyles.caption(
                                  context,
                                  color: colors.text3,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 2. Settings / Configuration
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: colors.card,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: colors.cardBorder),
                    boxShadow: colors.shadowSm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Plan details',
                        style: AppTextStyles.headingSmall(
                          context,
                          color: colors.text,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Active Status',
                                style: AppTextStyles.caption(
                                  context,
                                  color: colors.text3,
                                ),
                              ),
                              Text(
                                member.isActive ? 'Active' : 'Inactive',
                                style: AppTextStyles.bodyLarge(
                                  context,
                                  color: colors.text,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(
                            width: 132,
                            child: AppButton(
                              text: member.isActive ? 'Deactivate' : 'Activate',
                              backgroundColor: member.isActive
                                  ? colors.red
                                  : colors.green,
                              height: 36,
                              onPressed: _isLoading
                                  ? null
                                  : () => _toggleActiveStatus(member, messId),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Current Plan',
                                style: AppTextStyles.caption(
                                  context,
                                  color: colors.text3,
                                ),
                              ),
                              Text(
                                planLabel,
                                style: AppTextStyles.bodyLarge(
                                  context,
                                  color: colors.text,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(
                            width: 152,
                            child: member.plan == 'full'
                                ? AppButton(
                                    text: 'Switch to Half',
                                    height: 36,
                                    onPressed: _isLoading
                                        ? null
                                        : () =>
                                              _changePlan(member, messId, 'half'),
                                  )
                                : AppButton(
                                    text: 'Switch to Full',
                                    height: 36,
                                    onPressed: _isLoading
                                        ? null
                                        : () =>
                                              _changePlan(member, messId, 'full'),
                                  ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 3. Stats & History Overview (leaves history stream query)
                Text(
                  'Leaves & History logs',
                  style: AppTextStyles.headingSmall(
                    context,
                    color: colors.text,
                  ),
                ),
                const SizedBox(height: 12),

                // Stream leaves count dynamically
                StreamBuilder<List<LeaveModel>>(
                  stream: FirebaseFirestore.instance
                      .collection('messes')
                      .doc(messId)
                      .collection('leaves')
                      .where('memberId', isEqualTo: member.id)
                      .snapshots()
                      .map(
                        (snap) => snap.docs
                            .map(
                              (doc) => LeaveModel.fromJson(doc.data(), doc.id),
                            )
                            .toList(),
                      ),
                  builder: (context, snapshot) {
                    final leaves = snapshot.data ?? [];
                    final approved = leaves
                        .where((l) => l.status == 'approved')
                        .length;
                    final pending = leaves
                        .where((l) => l.status == 'pending')
                        .length;

                    return Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: StatCard(
                                title: 'Leaves Taken',
                                value: '$approved Days',
                                icon: Icons.check_circle_outline,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: StatCard(
                                title: 'Pending Leaves',
                                value: '$pending Requests',
                                icon: Icons.hourglass_empty,
                                textColor: pending > 0 ? colors.orange : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        AppButton(
                          text: 'Export Monthly Statement PDF',
                          icon: const Icon(Icons.picture_as_pdf, size: 18),
                          backgroundColor: colors.cardBorder,
                          textColor: colors.text,
                          isLoading: _isLoading,
                          onPressed: () => _exportPdfReport(member, messId),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
