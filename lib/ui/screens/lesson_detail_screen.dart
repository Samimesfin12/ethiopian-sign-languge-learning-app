import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_colors.dart';
import '../../data/ethsl_content.dart';
import '../../i18n/translations.dart';
import '../../state/language_controller.dart';
import '../../state/progress_controller.dart';

class LessonDetailScreen extends StatelessWidget {
  final LessonCategory category;
  final void Function(LessonCategory category, LessonSign sign) onSelectVideo;

  const LessonDetailScreen({
    super.key,
    required this.category,
    required this.onSelectVideo,
  });

  Color _parseHexColor(String hex) {
    final cleaned = hex.replaceFirst('#', '');
    return Color(int.parse('FF$cleaned', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageController>();
    final progress = context.watch<ProgressController>();

    final items = lessons[category.id] ?? [];
    final completedCount = items.where((i) => progress.completedLessons.contains(i.id)).length;

    final color = _parseHexColor(category.colorHex);

    return Scaffold(
      backgroundColor: AppColors.bgGray,
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(24, 26, 24, 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [color.withOpacity(0.87), color],
              ),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(26)),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(category.icon, style: const TextStyle(fontSize: 54)),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              lang.language == AppLanguage.en ? category.title : category.titleAm,
                              style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              category.description,
                              style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _StatPill(
                          label: lang.language == AppLanguage.en ? 'Lessons' : 'ትምህርቶች',
                          value: items.length.toString(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatPill(
                          label: lang.language == AppLanguage.en ? 'Completed' : 'ተጠናቋል',
                          value: completedCount.toString(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final isCompleted = progress.completedLessons.contains(item.id);
                final isLocked = index > 0 && !progress.completedLessons.contains(items[index - 1].id);

                return GestureDetector(
                  onTap: () {
                    if (isLocked) return;
                    onSelectVideo(category, item);
                  },
                  child: Opacity(
                    opacity: isLocked ? 0.55 : 1,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2)),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.13),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Center(
                              child: Text(isLocked ? '🔒' : item.thumbnail, style: const TextStyle(fontSize: 22)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  lang.language == AppLanguage.en ? item.sign : item.signAm,
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  lang.language == AppLanguage.en ? item.signAm : item.sign,
                                  style: const TextStyle(fontSize: 13, color: Colors.black54),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (isCompleted)
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: AppColors.primaryGreen,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Icon(Icons.check, size: 18, color: Colors.white),
                            )
                          else if (isLocked)
                            Text(
                              lang.language == AppLanguage.en ? 'Locked' : 'ተቆልፏል',
                              style: const TextStyle(fontSize: 12, color: Colors.black45),
                            )
                          else
                            Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.black26, width: 2),
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final String value;

  const _StatPill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}

