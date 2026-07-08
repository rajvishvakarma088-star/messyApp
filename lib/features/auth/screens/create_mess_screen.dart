import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/utils/validators.dart';
import '../widgets/auth_form_card.dart';
import '../../../models/mess_model.dart';
import '../../../models/member_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/mess_service.dart';
import '../../../services/member_service.dart';

class CreateMessScreen extends ConsumerStatefulWidget {
  const CreateMessScreen({super.key});

  @override
  ConsumerState<CreateMessScreen> createState() => _CreateMessScreenState();
}

class _CreateMessScreenState extends ConsumerState<CreateMessScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _upiController = TextEditingController();

  final _fullPlanController = TextEditingController(text: '2800');
  final _halfPlanController = TextEditingController(text: '1600');
  final _morningRateController = TextEditingController(text: '50');
  final _eveningRateController = TextEditingController(text: '50');
  final _maintenanceController = TextEditingController(text: '100');
  final _maxLeavesController = TextEditingController(text: '10');

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Pre-populate owner phone if available
    final firebaseUser = ref.read(authServiceProvider).currentUser;
    if (firebaseUser != null && firebaseUser.phoneNumber != null) {
      _phoneController.text = firebaseUser.phoneNumber!.replaceAll('+91', '');
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _upiController.dispose();
    _fullPlanController.dispose();
    _halfPlanController.dispose();
    _morningRateController.dispose();
    _eveningRateController.dispose();
    _maintenanceController.dispose();
    _maxLeavesController.dispose();
    super.dispose();
  }

  void _submitMess() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final userProfile = ref.read(userProfileProvider).value;
    if (userProfile == null) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('User profile not loaded'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final newMessId = FirebaseFirestore.instance.collection('messes').doc().id;

    final newMess = MessModel(
      id: newMessId,
      name: _nameController.text.trim(),
      address: _addressController.text.trim(),
      ownerId: userProfile.uid,
      ownerPhone: _phoneController.text.trim(),
      upiId: _upiController.text.trim(),
      monthlyPlanFull: double.parse(_fullPlanController.text),
      monthlyPlanHalf: double.parse(_halfPlanController.text),
      morningMealRate: double.parse(_morningRateController.text),
      eveningMealRate: double.parse(_eveningRateController.text),
      maintenanceCharge: double.parse(_maintenanceController.text),
      maxLeavesPerMonth: int.parse(_maxLeavesController.text),
      createdAt: DateTime.now(),
    );

    final ownerMember = MemberModel(
      id: userProfile.uid,
      name: userProfile.name,
      phone: userProfile.phone,
      email: userProfile.email,
      plan: 'full',
      userId: userProfile.uid,
      joinDate: DateTime.now(),
      isActive: true,
      role: 'owner',
    );

    try {
      // 1. Create Mess
      final messService = MessService();
      await messService.createMess(newMess);

      // 2. Add Owner as first member
      final memberService = MemberService();
      await memberService.addMember(newMessId, ownerMember);

      // 3. Update User Profile with Mess ID
      await ref.read(authServiceProvider).updateUserProfile(userProfile.uid, {
        'messId': newMessId,
        'memberId': userProfile.uid,
      });

      // Refresh Provider
      ref.invalidate(userProfileProvider);
      await ref.read(userProfileProvider.future);

      if (!mounted) return;
      context.go('/owner/home');
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error creating mess: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        title: const Text('Setup Your Mess'),
        backgroundColor: colors.bg,
        foregroundColor: colors.text,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              AuthFormCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mess Details',
                      style: AppTextStyles.headingSmall(
                        context,
                        color: colors.yellowDark,
                      ),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Mess Name',
                      hintText: 'e.g., Shri Sai Bhavan',
                      controller: _nameController,
                      validator: (val) =>
                          Validators.validateRequired(val, 'Mess Name'),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Address',
                      hintText: 'e.g., Lane 3, PG Hostel Area',
                      controller: _addressController,
                      validator: (val) =>
                          Validators.validateRequired(val, 'Address'),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'UPI ID for Payments',
                      hintText: 'e.g., owner@upi',
                      controller: _upiController,
                      validator: Validators.validateUpiId,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Owner Contact Phone',
                      hintText: '10-digit number',
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      validator: Validators.validatePhone,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AuthFormCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pricing & Rules (₹)',
                      style: AppTextStyles.headingSmall(
                        context,
                        color: colors.yellowDark,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            label: 'Full Plan (Monthly)',
                            controller: _fullPlanController,
                            keyboardType: TextInputType.number,
                            validator: (val) => Validators.validateRequired(
                              val,
                              'Full Plan Rate',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppTextField(
                            label: 'Half Plan (Monthly)',
                            controller: _halfPlanController,
                            keyboardType: TextInputType.number,
                            validator: (val) => Validators.validateRequired(
                              val,
                              'Half Plan Rate',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            label: 'Morning Meal Rate',
                            controller: _morningRateController,
                            keyboardType: TextInputType.number,
                            validator: (val) => Validators.validateRequired(
                              val,
                              'Morning Rate',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppTextField(
                            label: 'Evening Meal Rate',
                            controller: _eveningRateController,
                            keyboardType: TextInputType.number,
                            validator: (val) => Validators.validateRequired(
                              val,
                              'Evening Rate',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            label: 'Maintenance Flat',
                            controller: _maintenanceController,
                            keyboardType: TextInputType.number,
                            validator: (val) => Validators.validateRequired(
                              val,
                              'Maintenance Charge',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppTextField(
                            label: 'Max Leaves / Month',
                            controller: _maxLeavesController,
                            keyboardType: TextInputType.number,
                            validator: (val) => Validators.validateRequired(
                              val,
                              'Max Leaves limit',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              AppButton(
                text: 'Create Mess & Go to Dashboard',
                isLoading: _isLoading,
                onPressed: _submitMess,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
