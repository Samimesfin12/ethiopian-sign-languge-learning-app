import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_colors.dart';
import '../../i18n/translations.dart';
import '../../state/auth_controller.dart';
import '../../state/language_controller.dart';
import '../../state/progress_controller.dart';

class ProfileScreen extends StatelessWidget {
  final VoidCallback onLogout;
  final VoidCallback onEditProfile;

  const ProfileScreen({super.key, required this.onLogout, required this.onEditProfile});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageController>();
    final progress = context.watch<ProgressController>();

    return Scaffold(
      backgroundColor: AppColors.bgGray,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primaryGreen, AppColors.darkerGreen],
                  ),
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Center(child: Text('👋', style: TextStyle(fontSize: 30))),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lang.language == AppLanguage.en ? (progress.userName.isNotEmpty ? progress.userName : 'Your Profile') : 'የእርስዎ መገለጫ',
                                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                lang.language == AppLanguage.en ? 'Track your progress' : 'እድገትዎን ይከታተሉ',
                                style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      children: [
                        _StatTile(value: '${progress.signsLearned}', label: lang.t('signsLearned')),
                        _StatTile(value: '${progress.streak}', label: lang.t('streak')),
                        _StatTile(value: '${progress.totalTimeMinutes}h', label: lang.t('totalTime')),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 22, 24, 26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(lang.t('settings'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                    const SizedBox(height: 14),

                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text('🌐', style: TextStyle(fontSize: 26)),
                              const SizedBox(width: 10),
                              Text(
                                lang.language == AppLanguage.en ? 'Language' : 'ቋንቋ',
                                style: const TextStyle(fontWeight: FontWeight.w900),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _SegmentBtn(
                                  active: lang.language == AppLanguage.en,
                                  label: 'English',
                                  onTap: () => lang.setLanguage(AppLanguage.en),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _SegmentBtn(
                                  active: lang.language == AppLanguage.am,
                                  label: 'አማርኛ',
                                  onTap: () => lang.setLanguage(AppLanguage.am),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),
                    // Edit profile button
                    const SizedBox(height: 0),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.textDark, elevation: 0, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                        onPressed: onEditProfile,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('✏️', style: TextStyle(fontSize: 22)),
                            const SizedBox(width: 10),
                            Text(lang.language == AppLanguage.en ? 'Edit Profile' : 'መገለጫን ያስተካክሉ', style: const TextStyle(fontWeight: FontWeight.w900)),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.red,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                            side: const BorderSide(color: Color(0xFFFFCDD2)),
                          ),
                        ),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text(lang.language == AppLanguage.en ? 'Log Out?' : 'ውጣ?'),
                              content: Text(
                                lang.language == AppLanguage.en
                                    ? 'Are you sure you want to log out?'
                                    : 'እርግጠኛ ነዎት መውጣት ይፈልጋሉ?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(false),
                                  child: Text(lang.language == AppLanguage.en ? 'Cancel' : 'ይቅር'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(true),
                                  child: Text(lang.language == AppLanguage.en ? 'Log Out' : 'ውጣ', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w800)),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            context.read<AuthController>().logout();
                            onLogout();
                          }
                        },
                        child: Text(lang.language == AppLanguage.en ? 'Log Out' : 'ውጣ', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String value;
  final String label;

  const _StatTile({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.10),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value, style: const TextStyle(color: AppColors.yellow, fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _SegmentBtn extends StatelessWidget {
  final bool active;
  final String label;
  final VoidCallback onTap;

  const _SegmentBtn({required this.active, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: active ? AppColors.primaryGreen : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: active ? Colors.white : Colors.grey.shade700,
            ),
          ),
        ),
      ),
    );
  }
}

