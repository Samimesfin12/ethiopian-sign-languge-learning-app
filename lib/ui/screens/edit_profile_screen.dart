import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_colors.dart';
import '../../i18n/translations.dart';
import '../../state/auth_controller.dart';
import '../../state/language_controller.dart';
import '../../state/progress_controller.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();

  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final progress = Provider.of<ProgressController>(context, listen: false);
    _nameController.text = progress.userName;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageController>();
    final auth = context.watch<AuthController>();
    final progress = context.watch<ProgressController>();

    // Keep controllers aligned if user changes (e.g., after saving)
    if (auth.user != null) {
      if (_emailController.text.isEmpty) _emailController.text = auth.user!.email;
      if (_nameController.text.isEmpty) _nameController.text = auth.user!.fullName;
    }

    return Scaffold(
      backgroundColor: AppColors.bgGray,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primaryGreen, AppColors.darkerGreen],
                ),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    lang.language == AppLanguage.en ? 'Edit Profile' : 'መገለጫን ያስተካክሉ',
                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 26),
                children: [
                  const SizedBox(height: 6),
                  Column(
                    children: [
                      Container(
                        width: 92,
                        height: 92,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [AppColors.primaryGreen, AppColors.darkerGreen],
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(child: Text('👋', style: TextStyle(fontSize: 44))),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        lang.language == AppLanguage.en ? 'Change Photo' : 'ፎቶ ይቀይሩ',
                        style: const TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _LabeledBox(
                    label: lang.language == AppLanguage.en ? 'Full Name' : 'ሙሉ ስም',
                    child: TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(border: InputBorder.none),
                      style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.textDark),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _LabeledBox(
                    label: lang.language == AppLanguage.en ? 'Email' : 'ኢሜይል',
                    child: TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(border: InputBorder.none),
                      style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.textDark),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    lang.language == AppLanguage.en ? 'Change Password' : 'የይለፍ ቃል ይቀይሩ',
                    style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.textDark, fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  _LabeledBox(
                    label: lang.language == AppLanguage.en ? 'Current Password' : 'የአሁኑ የይለፍ ቃል',
                    child: TextField(
                      controller: _currentPasswordController,
                      obscureText: true,
                      decoration: const InputDecoration(border: InputBorder.none),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _LabeledBox(
                    label: lang.language == AppLanguage.en ? 'New Password' : 'አዲስ የይለፍ ቃል',
                    child: TextField(
                      controller: _newPasswordController,
                      obscureText: true,
                      decoration: const InputDecoration(border: InputBorder.none),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _LabeledBox(
                    label: lang.language == AppLanguage.en ? 'Confirm New Password' : 'አዲስ የይለፍ ቃል ያረጋግጡ',
                    child: TextField(
                      controller: _confirmPasswordController,
                      obscureText: true,
                      decoration: const InputDecoration(border: InputBorder.none),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (_newPasswordController.text.isNotEmpty &&
                      _confirmPasswordController.text.isNotEmpty &&
                      _newPasswordController.text != _confirmPasswordController.text)
                    const Text(
                      'Passwords do not match',
                      style: TextStyle(color: Colors.red, fontWeight: FontWeight.w800, fontSize: 12),
                    ),
                  const SizedBox(height: 18),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () async {
                        final name = _nameController.text.trim();
                        final email = _emailController.text.trim();

                        if (name.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Name is required')),
                          );
                          return;
                        }
                        final ok = await auth.updateProfile(name, email);
                        if (!ok) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Failed to update profile')),
                          );
                          return;
                        }

                        final newPassword = _newPasswordController.text.trim();
                        final currentPassword = _currentPasswordController.text.trim();
                        final confirmPassword = _confirmPasswordController.text.trim();

                        if (newPassword.isNotEmpty) {
                          if (newPassword != confirmPassword) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Passwords do not match')),
                            );
                            return;
                          }

                          final user = auth.user;
                          if (user == null) return;
                          if (currentPassword != user.password) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Current password is incorrect')),
                            );
                            return;
                          }

                          final passOk = await auth.updatePassword(newPassword);
                          if (!passOk) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Failed to update password')),
                            );
                            return;
                          }
                        }

                        // Refresh progress name
                        if (auth.user != null) {
                          await progress.loadForUser(auth.user!);
                        }

                        Navigator.of(context).pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(lang.language == AppLanguage.en ? 'Save Changes' : 'ለውጦችን አስቀምጥ', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LabeledBox extends StatelessWidget {
  final String label;
  final Widget child;

  const _LabeledBox({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w800, fontSize: 12)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

