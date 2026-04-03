import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_colors.dart';
import '../../data/ethsl_content.dart';
import '../../i18n/translations.dart';
import '../../state/auth_controller.dart';
import '../../state/language_controller.dart';
import '../../state/progress_controller.dart';

class QuizScreen extends StatefulWidget {
  final String categoryId;

  const QuizScreen({super.key, required this.categoryId});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int currentQuestion = 0;
  int score = 0;
  String? selectedAnswer;
  bool showFeedback = false;
  bool quizComplete = false;
  bool _isAdvancing = false;

  late final List<QuizQuestion> questions;

  @override
  void initState() {
    super.initState();
    questions = quizQuestions[widget.categoryId] ?? quizQuestions['greetings'] ?? const [];
  }

  double get progressPercent => questions.isEmpty ? 0 : ((currentQuestion + 1) / questions.length) * 100.0;

  Future<void> handleAnswer(String answer) async {
    if (showFeedback || _isAdvancing || quizComplete) return;
    if (questions.isEmpty) return;

    final question = questions[currentQuestion];
    setState(() {
      selectedAnswer = answer;
      showFeedback = true;
    });

    final bool correct = question.type == 'watchAndChoose'
        ? answer == question.correctAnswer
        : answer == question.correctVideo;

    if (correct) {
      score += 1;
    }

    _isAdvancing = true;
    await Future<void>.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    if (currentQuestion < questions.length - 1) {
      setState(() {
        currentQuestion += 1;
        selectedAnswer = null;
        showFeedback = false;
      });
    } else {
      // Finish quiz
      final finalScore = correct ? score : score; // score already incremented when correct
      final percent = (finalScore / questions.length) * 100.0;

      final auth = context.read<AuthController>();
      final progress = context.read<ProgressController>();
      final user = auth.user;
      if (user != null) {
        await progress.updateQuizScore(userId: user.id, category: widget.categoryId, scorePercent: percent);
      }

      setState(() {
        quizComplete = true;
      });
    }

    _isAdvancing = false;
  }

  void reset() {
    setState(() {
      currentQuestion = 0;
      score = 0;
      selectedAnswer = null;
      showFeedback = false;
      quizComplete = false;
      _isAdvancing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageController>();

    if (questions.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.primaryGreen,
        body: SafeArea(
          child: Center(
            child: Text(lang.language == AppLanguage.en ? 'No questions found' : 'No ጥያቄዎች አልተገኙም', style: const TextStyle(color: Colors.white)),
          ),
        ),
      );
    }

    if (quizComplete) {
      final percentage = (score / questions.length) * 100.0;
      final passed = percentage >= 80;

      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primaryGreen, AppColors.darkerGreen],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        children: [
                          Text(passed ? '🎉' : '💪', style: const TextStyle(fontSize: 78)),
                          const SizedBox(height: 8),
                          Text(
                            passed
                                ? (lang.language == AppLanguage.en ? 'Excellent Work!' : 'በጣም ጥሩ!')
                                : (lang.language == AppLanguage.en ? 'Keep Practicing!' : 'መለማመድ ቀጥል!'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 28),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            lang.language == AppLanguage.en
                                ? 'You scored $score out of ${questions.length}'
                                : 'ከ ${questions.length} ${score} አግኝተዋል',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 15),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: 140,
                            height: 140,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                CircularProgressIndicator(
                                  value: percentage / 100.0,
                                  strokeWidth: 12,
                                  backgroundColor: Colors.white.withOpacity(0.2),
                                  valueColor: AlwaysStoppedAnimation<Color>(passed ? AppColors.yellow : AppColors.red),
                                ),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text('${percentage.round()}%', style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w900)),
                                    const SizedBox(height: 6),
                                    Text(lang.language == AppLanguage.en ? 'Score' : 'ውጤት', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14)),
                                  ],
                                )
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.10),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Text(
                              passed
                                  ? (lang.language == AppLanguage.en
                                      ? '✨ You have mastered this category! Ready for the next challenge?'
                                      : '✨ ይህን ምድብ አጠናቀዋል! ለቀጣይ ፈተና ዝግጁ ኖት?')
                                  : (lang.language == AppLanguage.en
                                      ? '💪 Review the lessons and try again to improve your score!'
                                      : '💪 ትምህርቶቹን ከገመገሙ በኋላ ውጤትዎን ለማሻሻል እንደገና ይሞክሩ!'),
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14),
                            ),
                          ),
                          const SizedBox(height: 18),
                          SizedBox(
                            width: double.infinity,
                            child: Column(
                              children: [
                                SizedBox(
                                  height: 56,
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: () => Navigator.of(context).pop(true),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: AppColors.primaryGreen,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                    ),
                                    child: Text(lang.language == AppLanguage.en ? 'Continue Learning' : 'መማር ቀጥል', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  height: 56,
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: reset,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.white.withOpacity(0.20),
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                    ),
                                    child: Text(lang.language == AppLanguage.en ? 'Try Again' : 'እንደገና ሞክር', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final question = questions[currentQuestion];

    return Scaffold(
      backgroundColor: AppColors.bgGray,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primaryGreen, AppColors.darkerGreen],
                ),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                      ),
                      Expanded(
                        child: Text(
                          lang.language == AppLanguage.en ? 'Quiz ${currentQuestion + 1}/${questions.length}' : 'ፈተና ${currentQuestion + 1}/${questions.length}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.20),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: FractionallySizedBox(
                        widthFactor: (progressPercent / 100.0).clamp(0.0, 1.0),
                        child: Container(
                          color: AppColors.yellow,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lang.language == AppLanguage.en ? question.question : question.questionAm,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.textDark),
                      ),
                      if (question.type == 'watchAndChoose')
                        Container(
                          margin: const EdgeInsets.only(top: 14, bottom: 18),
                          height: 220,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade800,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Center(child: Text('✋', style: TextStyle(fontSize: 78))),
                        ),

                      if (question.type == 'watchAndChoose')
                        Column(
                          children: (question.options ?? []).asMap().entries.map((entry) {
                            final option = entry.value;
                            final isSelected = selectedAnswer == option;
                            final correctAnswer = question.correctAnswer;
                            final isCorrectOption = option == correctAnswer;
                            final isCorrectSelected = isSelected && isCorrectOption;

                            Color bg;
                            Color fg;
                            if (!showFeedback) {
                              bg = Colors.white;
                              fg = AppColors.textDark;
                            } else if (isSelected) {
                              bg = isCorrectSelected ? AppColors.primaryGreen : AppColors.red;
                              fg = Colors.white;
                            } else if (isCorrectOption) {
                              bg = AppColors.primaryGreen.withOpacity(0.12);
                              fg = AppColors.primaryGreen;
                            } else {
                              bg = Colors.white;
                              fg = Colors.grey.shade400;
                            }

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: showFeedback ? null : () => handleAnswer(option),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: bg,
                                    foregroundColor: fg,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          option,
                                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (showFeedback) ...[
                                        if (isSelected)
                                          Text(
                                            isCorrectSelected ? '✓' : '✗',
                                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                                          )
                                        else if (isCorrectOption)
                                          const Text('✓', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),

                      if (question.type == 'chooseVideo')
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: (question.videos ?? []).length,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 1,
                          ),
                          itemBuilder: (context, idx) {
                            final videoUrl = (question.videos ?? [])[idx];
                            final selected = selectedAnswer == videoUrl;
                            final correct = videoUrl == question.correctVideo;

                            Color bg;
                            if (!showFeedback) {
                              bg = Colors.white;
                            } else if (selected) {
                              bg = correct ? AppColors.primaryGreen : AppColors.red;
                            } else if (correct) {
                              bg = AppColors.primaryGreen.withOpacity(0.12);
                            } else {
                              bg = Colors.grey.shade200;
                            }

                            return SizedBox(
                              child: ElevatedButton(
                                onPressed: showFeedback ? null : () => handleAnswer(videoUrl),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: bg,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                ),
                                child: Stack(
                                  children: [
                                    const Center(child: Text('✋', style: TextStyle(fontSize: 46))),
                                    if (showFeedback && selected)
                                      Center(
                                        child: Text(correct ? '✓' : '✗', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white)),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),

                      if (showFeedback)
                        Container(
                          margin: const EdgeInsets.only(top: 18),
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.primaryGreen.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.primaryGreen.withOpacity(0.0)),
                          ),
                          child: Builder(builder: (context) {
                            final correct = selectedAnswer != null
                                ? (question.type == 'watchAndChoose'
                                    ? selectedAnswer == question.correctAnswer
                                    : selectedAnswer == question.correctVideo)
                                : false;
                            final isCorrect = correct;
                            return Row(
                              children: [
                                Text(isCorrect ? '🎉' : '💪', style: const TextStyle(fontSize: 26)),
                                const SizedBox(width: 10),
                                Text(
                                  isCorrect
                                      ? (lang.language == AppLanguage.en ? 'Correct!' : 'ትክክል!')
                                      : (lang.language == AppLanguage.en ? 'Try again next time!' : 'በሚቀጥለው ጊዜ ይሞክሩ!'),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: isCorrect ? AppColors.primaryGreen : AppColors.red,
                                  ),
                                ),
                              ],
                            );
                          }),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

