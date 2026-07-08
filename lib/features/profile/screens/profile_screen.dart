import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/mess_provider.dart';
import '../../../providers/theme_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final ImagePicker _picker = ImagePicker();
  File? _imageFile;
  bool _isLoading = false;

  void _pickAvatar() async {
    try {
      final pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
      );
      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
        });

        // In production: upload `_imageFile` to Firebase Storage
        // and update `avatarUrl` inside the member/user document.
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Avatar selected (Upload to Storage placeholder)'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error selecting image: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _signOut() async {
    setState(() => _isLoading = true);
    try {
      await ref.read(authServiceProvider).signOut();

      // Invalidate providers
      ref.invalidate(userProfileProvider);
      ref.invalidate(currentMemberProvider);
      ref.invalidate(currentMessProvider);

      if (mounted) {
        context.go('/login');
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Sign out failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _leaveMess(String messId, String uid) async {
    // Show confirmation dialog first
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave Mess?'),
        content: const Text(
          'Are you sure you want to leave this mess? Your attendance history will be archived.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );

    if (confirm != true) return;
    if (!mounted) return;

    setState(() => _isLoading = true);

    try {
      // Clear messId in user profile doc
      await ref.read(authServiceProvider).updateUserProfile(uid, {
        'messId': '',
      });

      ref.invalidate(userProfileProvider);
      await ref.read(userProfileProvider.future);

      if (mounted) {
        context.go('/join-mess');
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final themeNotifier = ref.watch(themeProvider.notifier);
    final themeMode = ref.watch(themeProvider);

    final user = ref.watch(userProfileProvider).value;
    final mess = ref.watch(currentMessProvider).value;

    if (user == null) {
      return Scaffold(
        backgroundColor: colors.bg,
        body: const Center(child: Text('Profile details not loaded.')),
      );
    }

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: colors.bg,
        foregroundColor: colors.text,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
        child: Column(
          children: [
            // 1. Avatar display
            Center(
              child: Stack(
                children: [
                  GestureDetector(
                    onTap: _pickAvatar,
                    child: CircleAvatar(
                      radius: 54,
                      backgroundColor: colors.yellowLight,
                      backgroundImage: _imageFile != null
                          ? FileImage(_imageFile!)
                          : null,
                      child: _imageFile == null
                          ? Text(
                              user.name.substring(0, 1).toUpperCase(),
                              style: TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                color: colors.yellowDark,
                              ),
                            )
                          : null,
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: colors.yellow,
                        shape: BoxShape.circle,
                        border: Border.all(color: colors.bg, width: 2),
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              user.name,
              style: AppTextStyles.headingMedium(context, color: colors.text),
            ),
            Text(
              user.phone,
              style: AppTextStyles.bodyMedium(context, color: colors.text2),
            ),
            const SizedBox(height: 24),

            // 2. Mess Info Card
            if (mess != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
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
                      'Active Mess',
                      style: AppTextStyles.caption(
                        context,
                        color: colors.text3,
                      ).copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      mess.name,
                      style: AppTextStyles.bodyLarge(
                        context,
                        color: colors.text,
                      ),
                    ),
                    Text(
                      mess.address,
                      style: AppTextStyles.bodyMedium(
                        context,
                        color: colors.text2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Role: ${user.role.toUpperCase()}',
                      style: AppTextStyles.caption(
                        context,
                        color: colors.yellowDark,
                      ).copyWith(fontWeight: FontWeight.bold),
                    ),
                    if (user.role == 'owner') ...[
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(
                            'Join Code: ',
                            style: AppTextStyles.bodyMedium(
                              context,
                              color: colors.text2,
                            ),
                          ),
                          SelectableText(
                            mess.joinCode,
                            style:
                                AppTextStyles.bodyLarge(
                                  context,
                                  color: colors.yellowDark,
                                ).copyWith(
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.2,
                                ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: Icon(
                              Icons.copy,
                              size: 16,
                              color: colors.yellowDark,
                            ),
                            constraints: const BoxConstraints(),
                            padding: EdgeInsets.zero,
                            onPressed: () {
                              Clipboard.setData(
                                ClipboardData(text: mess.joinCode),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Join Code copied to clipboard!',
                                  ),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

            const SizedBox(height: 20),

            // 3. Application Settings
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colors.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: colors.cardBorder),
                boxShadow: colors.shadowSm,
              ),
              child: Column(
                children: [
                  // Edit Profile Option
                  ListTile(
                    leading: Icon(Icons.edit_outlined, color: colors.text2),
                    title: Text(
                      'Edit Profile Details',
                      style: AppTextStyles.bodyLarge(
                        context,
                        color: colors.text,
                      ),
                    ),
                    trailing: Icon(Icons.chevron_right, color: colors.text3),
                    onTap: () => context.push('/profile/edit'),
                  ),
                  const Divider(height: 1),
                  // Dark Mode Switch
                  SwitchListTile(
                    secondary: Icon(
                      Icons.dark_mode_outlined,
                      color: colors.text2,
                    ),
                    title: Text(
                      'Dark Theme Mode',
                      style: AppTextStyles.bodyLarge(
                        context,
                        color: colors.text,
                      ),
                    ),
                    value: themeMode == ThemeMode.dark,
                    activeThumbColor: colors.yellow,
                    onChanged: (val) {
                      themeNotifier.toggleTheme();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 4. Critical actions
            if (user.role == 'member' && mess != null)
              AppButton(
                text: 'Leave Mess',
                backgroundColor: colors.red,
                isOutlined: true,
                onPressed: _isLoading
                    ? null
                    : () => _leaveMess(mess.id, user.uid),
              ),

            const SizedBox(height: 12),
            AppButton(
              text: 'Sign Out',
              isLoading: _isLoading,
              onPressed: _signOut,
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
