import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/utils/validators.dart';
import '../widgets/auth_form_card.dart';
import '../../../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isEmailMode = false;
  bool _isOtpSent = false;
  bool _isSignUpMode = false;
  bool _isLoading = false;
  String _verificationId = '';

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _sendOtp() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final authService = ref.read(authServiceProvider);
    final rawPhone = _phoneController.text.trim();
    // Auto add +91 prefix
    final formattedPhone = rawPhone.startsWith('+') ? rawPhone : '+91$rawPhone';

    try {
      await authService.verifyPhoneNumber(
        phoneNumber: formattedPhone,
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Automatic SMS code handling
          final creds = await authService.signInWithCredential(credential);
          _handlePostAuth(creds.user);
        },
        verificationFailed: (FirebaseAuthException e) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.message ?? 'Verification failed'),
              backgroundColor: Colors.red,
            ),
          );
        },
        codeSent: (String verificationId, int? resendToken) {
          setState(() {
            _verificationId = verificationId;
            _isOtpSent = true;
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('OTP sent successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
      );
    } catch (e) {
      setState(() => _isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _verifyOtp() async {
    if (_otpController.text.length != 6) return;
    setState(() => _isLoading = true);

    final credential = PhoneAuthProvider.credential(
      verificationId: _verificationId,
      smsCode: _otpController.text.trim(),
    );

    try {
      final creds = await ref
          .read(authServiceProvider)
          .signInWithCredential(credential);
      _handlePostAuth(creds.user);
    } catch (e) {
      setState(() => _isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Invalid OTP: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _loginWithEmail() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final creds = await ref
          .read(authServiceProvider)
          .signInWithEmail(
            _emailController.text.trim(),
            _passwordController.text.trim(),
          );
      _handlePostAuth(creds.user);
    } catch (e) {
      setState(() => _isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Login failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _signUpWithEmail() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final creds = await ref
          .read(authServiceProvider)
          .signUpWithEmail(
            _emailController.text.trim(),
            _passwordController.text.trim(),
          );
      _handlePostAuth(creds.user);
    } catch (e) {
      setState(() => _isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Sign up failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _handlePostAuth(User? user) async {
    if (user == null) {
      setState(() => _isLoading = false);
      return;
    }
    // Invalidate profile provider to fetch user details
    ref.invalidate(userProfileProvider);
    final userProfile = await ref.refresh(userProfileProvider.future);

    if (!mounted) return;

    if (userProfile == null) {
      // New user, send to register screen
      context.go('/register');
    } else {
      if (userProfile.messId.isEmpty) {
        context.go(userProfile.role == 'owner' ? '/create-mess' : '/join-mess');
      } else {
        context.go(
          userProfile.role == 'owner' ? '/owner/home' : '/member/home',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.bg,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'GharKa',
                style: AppTextStyles.headingLarge(
                  context,
                  color: colors.yellowDark,
                ).copyWith(fontSize: 36),
              ),
              const SizedBox(height: 4),
              Text(
                'Ghar jaisa khana',
                style: AppTextStyles.caption(
                  context,
                  color: colors.text3,
                ).copyWith(fontStyle: FontStyle.italic),
              ),
              const SizedBox(height: 32),
              AuthFormCard(
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Text(
                        _isEmailMode
                            ? (_isSignUpMode
                                  ? 'Sign Up with Email'
                                  : 'Sign In with Email')
                            : 'Verify Mobile Number',
                        style: AppTextStyles.headingMedium(
                          context,
                          color: colors.text,
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (_isEmailMode) ...[
                        AppTextField(
                          label: 'Email Address',
                          hintText: 'name@email.com',
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          validator: Validators.validateEmail,
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: 'Password',
                          hintText: '••••••',
                          controller: _passwordController,
                          obscureText: true,
                          validator: (val) =>
                              Validators.validateRequired(val, 'Password'),
                        ),
                        const SizedBox(height: 24),
                        AppButton(
                          text: _isSignUpMode ? 'Sign Up' : 'Sign In',
                          isLoading: _isLoading,
                          onPressed: _isSignUpMode
                              ? _signUpWithEmail
                              : _loginWithEmail,
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _isSignUpMode = !_isSignUpMode;
                            });
                          },
                          child: Text(
                            _isSignUpMode
                                ? 'Already have an account? Sign In'
                                : "Don't have an account? Sign Up",
                            style: TextStyle(color: colors.yellowDark),
                          ),
                        ),
                      ] else ...[
                        if (!_isOtpSent) ...[
                          AppTextField(
                            label: 'Phone Number',
                            hintText: 'Enter 10-digit number',
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            prefixIcon: const Padding(
                              padding: EdgeInsets.all(14.0),
                              child: Text(
                                '+91 ',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            validator: Validators.validatePhone,
                          ),
                          const SizedBox(height: 24),
                          AppButton(
                            text: 'Send OTP',
                            isLoading: _isLoading,
                            onPressed: _sendOtp,
                          ),
                        ] else ...[
                          AppTextField(
                            label: 'Enter 6-digit OTP',
                            hintText: '••••••',
                            controller: _otpController,
                            keyboardType: TextInputType.number,
                            validator: Validators.validateOtp,
                          ),
                          const SizedBox(height: 24),
                          AppButton(
                            text: 'Verify & Login',
                            isLoading: _isLoading,
                            onPressed: _verifyOtp,
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: () => setState(() => _isOtpSent = false),
                            child: Text(
                              'Change Phone Number',
                              style: TextStyle(color: colors.yellowDark),
                            ),
                          ),
                        ],
                      ],
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _isEmailMode = !_isEmailMode;
                            _isOtpSent = false;
                          });
                        },
                        child: Text(
                          _isEmailMode
                              ? 'Use Phone Number instead'
                              : 'Use Email / Password instead',
                          style: TextStyle(
                            color: colors.yellowDark,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("New owner? ", style: TextStyle(color: colors.text2)),
                  GestureDetector(
                    onTap: () {
                      context.go('/register');
                    },
                    child: Text(
                      "Create your mess →",
                      style: TextStyle(
                        color: colors.yellowDark,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
