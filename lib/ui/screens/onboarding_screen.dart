import 'package:flutter/material.dart';

import '../../app/app_colors.dart';
import '../../i18n/translations.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const OnboardingScreen({super.key, required this.onComplete});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final slides = const [
    {
      'emoji': '✋',
      'title': 'Learn Ethiopian Sign Language for free',
      'titleAm': 'የኢትዮጵያ የምልክት ቋንቋ በነጻ ይማሩ',
      'description': 'Master EthSL with structured lessons, videos, and quizzes',
      'descriptionAm': 'በተዋቀሩ ትምህርቶች፣ ቪዲዮዎች እና ፈተናዎች EthSL ይማሩ',
    },
    {
      'emoji': '📱',
      'title': 'Works offline – download lessons once',
      'titleAm': 'ከመስመር ውጭ ይሰራል - ትምህርቶችን አንዴ ያውርዱ',
      'description': 'Access all content without internet after downloading',
      'descriptionAm': 'ከማውረድ በኋላ ሁሉንም ይዘት ያለ ኢንተርኔት ይድረሱ',
    },
    {
      'emoji': '🇪🇹',
      'title': 'Culturally relevant content',
      'titleAm': 'ባህላዊ ተገቢ ይዘት',
      'description': 'Learn signs for injera, coffee ceremony, and Ethiopian traditions',
      'descriptionAm': 'ለእንጀራ፣ የቡና ስነ ስርዓት እና የኢትዮጵያ ባህላት ምልክቶችን ይማሩ',
    },
  ];

  int currentSlide = 0;
  AppLanguage _uiLanguage = AppLanguage.en;

  void next() {
    if (currentSlide == slides.length - 1) {
      widget.onComplete();
    } else {
      setState(() => currentSlide++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final slide = slides[currentSlide];
    final isEn = _uiLanguage == AppLanguage.en;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Language Toggle
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      children: [
                        _LangBtn(
                          label: 'English',
                          active: isEn,
                          onTap: () => setState(() => _uiLanguage = AppLanguage.en),
                        ),
                        _LangBtn(
                          label: 'አማርኛ',
                          active: !isEn,
                          onTap: () => setState(() => _uiLanguage = AppLanguage.am),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Slide content
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(slide['emoji'] as String, style: const TextStyle(fontSize: 72)),
                    const SizedBox(height: 16),
                    Text(
                      isEn ? slide['title'] as String : slide['titleAm'] as String,
                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.textDark),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Text(
                        isEn ? slide['description'] as String : slide['descriptionAm'] as String,
                        style: const TextStyle(fontSize: 15, color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Progress Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(slides.length, (i) {
                final active = i == currentSlide;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 6,
                  width: active ? 34 : 8,
                  decoration: BoxDecoration(
                    color: active ? AppColors.primaryGreen : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(999),
                  ),
                );
              }),
            ),
            const SizedBox(height: 10),

            // Buttons
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                      ),
                      onPressed: next,
                      child: Text(
                        currentSlide == slides.length - 1
                            ? (isEn ? 'Get Started' : 'ይጀምሩ')
                            : (isEn ? 'Next' : 'ቀጥል'),
                      ),
                    ),
                  ),
                  if (currentSlide < slides.length - 1)
                    TextButton(
                      onPressed: widget.onComplete,
                      child: Text(isEn ? 'Skip' : 'ዝለል', style: const TextStyle(color: Colors.grey)),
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

class _LangBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _LangBtn({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: active
            ? BoxDecoration(
                color: AppColors.primaryGreen,
                borderRadius: BorderRadius.circular(999),
              )
            : null,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: active ? Colors.white : Colors.grey.shade700,
          ),
        ),
      ),
    );
  }
}

