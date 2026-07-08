import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/utils/validators.dart';
import '../widgets/auth_form_card.dart';
import '../../../models/user_model.dart';
import '../../../providers/auth_provider.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  String _selectedRole = 'member'; // Default to resident / member
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(authServiceProvider).currentUser;
      if (user != null && user.email != null) {
        _emailController.text = user.email!;
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _submitProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final firebaseUser = ref.read(authServiceProvider).currentUser;
    if (firebaseUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Not authenticated. Please log in.'),
          backgroundColor: Colors.red,
        ),
      );
      context.go('/login');
      return;
    }

    final newUser = UserModel(
      uid: firebaseUser.uid,
      name: _nameController.text.trim(),
      phone: firebaseUser.phoneNumber ?? '',
      email: _emailController.text.trim(),
      role: _selectedRole,
      messId: '',
    );

    try {
      await ref.read(authServiceProvider).createUserProfile(newUser);
      ref.invalidate(userProfileProvider);
      await ref.read(userProfileProvider.future);

      if (!mounted) return;

      if (_selectedRole == 'owner') {
        context.go('/create-mess');
      } else {
        context.go('/join-mess');
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving profile: $e'),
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
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Complete Profile',
                style: AppTextStyles.headingLarge(context, color: colors.text),
              ),
              const SizedBox(height: 8),
              Text(
                'Tell us a bit about yourself',
                style: AppTextStyles.bodyMedium(context, color: colors.text3),
              ),
              const SizedBox(height: 24),
              AuthFormCard(
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      AppTextField(
                        label: 'Full Name',
                        hintText: 'John Doe',
                        controller: _nameController,
                        validator: (val) =>
                            Validators.validateRequired(val, 'Name'),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        label: 'Email Address (Optional)',
                        hintText: 'name@email.com',
                        controller: _emailController,
                        validator: Validators.validateEmail,
                      ),
                      const SizedBox(height: 24),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Choose Your Role',
                          style: AppTextStyles.caption(
                            context,
                            color: colors.text2,
                          ).copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedRole = 'member'),
                              child: Container(
                                height: 80,
                                decoration: BoxDecoration(
                                  color: _selectedRole == 'member'
                                      ? colors.yellowLight
                                      : colors.card,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: _selectedRole == 'member'
                                        ? colors.yellow
                                        : colors.cardBorder,
                                    width: 1.5,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text(
                                      '🙋',
                                      style: TextStyle(fontSize: 24),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      "I'm a resident",
                                      style: AppTextStyles.caption(
                                        context,
                                        color: colors.text,
                                      ).copyWith(fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedRole = 'owner'),
                              child: Container(
                                height: 80,
                                decoration: BoxDecoration(
                                  color: _selectedRole == 'owner'
                                      ? colors.yellowLight
                                      : colors.card,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: _selectedRole == 'owner'
                                        ? colors.yellow
                                        : colors.cardBorder,
                                    width: 1.5,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text(
                                      '🏪',
                                      style: TextStyle(fontSize: 24),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      "I own a mess",
                                      style: AppTextStyles.caption(
                                        context,
                                        color: colors.text,
                                      ).copyWith(fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      AppButton(
                        text: 'Continue',
                        isLoading: _isLoading,
                        onPressed: _submitProfile,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
