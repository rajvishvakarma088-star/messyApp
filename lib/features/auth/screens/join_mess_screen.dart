import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../widgets/auth_form_card.dart';
import '../../../models/mess_model.dart';
import '../../../models/member_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/mess_service.dart';
import '../../../services/member_service.dart';

class JoinMessScreen extends ConsumerStatefulWidget {
  const JoinMessScreen({super.key});

  @override
  ConsumerState<JoinMessScreen> createState() => _JoinMessScreenState();
}

class _JoinMessScreenState extends ConsumerState<JoinMessScreen> {
  final _codeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isSearching = false;
  bool _isJoining = false;
  MessModel? _foundMess;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _searchMess() async {
    final code = _codeController.text.trim();
    if (code.length < 6) return;

    setState(() {
      _isSearching = true;
      _foundMess = null;
    });

    try {
      final messService = MessService();
      final mess = await messService.getMessByJoinCode(code);
      setState(() {
        _foundMess = mess;
        _isSearching = false;
      });

      if (mess == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No mess found with this code. Check again!'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() => _isSearching = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _joinMess() async {
    if (_foundMess == null) return;
    setState(() => _isJoining = true);

    final userProfile = ref.read(userProfileProvider).value;
    if (userProfile == null) {
      setState(() => _isJoining = false);
      return;
    }

    try {
      final memberService = MemberService();
      final existingMember = await memberService.getMemberForUser(
        messId: _foundMess!.id,
        uid: userProfile.uid,
        linkedMemberId: userProfile.memberId,
        phone: userProfile.phone,
        email: userProfile.email,
      );

      var linkedMemberId = existingMember?.id ?? userProfile.uid;

      if (existingMember == null) {
        final newMember = MemberModel(
          id: userProfile.uid,
          name: userProfile.name,
          phone: userProfile.phone,
          email: userProfile.email,
          plan: 'full',
          userId: userProfile.uid,
          joinDate: DateTime.now(),
          isActive: true,
          role: 'member',
        );

        await memberService.addMember(_foundMess!.id, newMember);
      } else if (existingMember.userId != userProfile.uid) {
        try {
          await memberService.linkMemberToUser(
            _foundMess!.id,
            existingMember.id,
            userProfile.uid,
          );
        } catch (_) {
          // Firestore rules may still be outdated on first deploy.
        }
        linkedMemberId = existingMember.id;
      }

      // Link user profile
      await ref.read(authServiceProvider).updateUserProfile(userProfile.uid, {
        'messId': _foundMess!.id,
        'memberId': linkedMemberId,
      });

      // Refresh state
      ref.invalidate(userProfileProvider);
      await ref.read(userProfileProvider.future);

      if (!mounted) return;
      context.go('/member/home');
    } catch (e) {
      setState(() => _isJoining = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error joining: $e'),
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
        title: const Text('Join Mess'),
        backgroundColor: colors.bg,
        foregroundColor: colors.text,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            AuthFormCard(
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Text(
                      'Enter Mess Code',
                      style: AppTextStyles.headingMedium(
                        context,
                        color: colors.text,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Ask your Mess Owner for the 6-character join code.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMedium(
                        context,
                        color: colors.text2,
                      ),
                    ),
                    const SizedBox(height: 24),
                    AppTextField(
                      label: '6-Character Code',
                      hintText: 'e.g., A1B2C3',
                      controller: _codeController,
                      validator: (val) {
                        if (val == null || val.trim().length != 6) {
                          return 'Enter exactly 6 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    AppButton(
                      text: 'Lookup Mess',
                      isLoading: _isSearching,
                      onPressed: _searchMess,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (_foundMess != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colors.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: colors.yellow, width: 1.5),
                  boxShadow: colors.shadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            _foundMess!.name,
                            style: AppTextStyles.headingMedium(
                              context,
                              color: colors.text,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: colors.yellowLight,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Found ✔',
                            style: TextStyle(
                              color: colors.yellowDark,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: colors.text3,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _foundMess!.address,
                            style: AppTextStyles.bodyMedium(
                              context,
                              color: colors.text2,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.phone_outlined,
                          size: 16,
                          color: colors.text3,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _foundMess!.ownerPhone,
                          style: AppTextStyles.bodyMedium(
                            context,
                            color: colors.text2,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    AppButton(
                      text: 'Join this Mess',
                      isLoading: _isJoining,
                      onPressed: _joinMess,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
