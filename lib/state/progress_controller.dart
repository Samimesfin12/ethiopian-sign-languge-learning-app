import 'package:flutter/foundation.dart';

import '../data/db/app_database.dart';
import '../data/ethsl_content.dart';
import '../data/models.dart';

/// Progress controller mirroring `src/app/contexts/ProgressContext.tsx`.
class ProgressController extends ChangeNotifier {
  final AppDatabase db;

  int signsLearned = 0;
  int streak = 0;
  int totalTimeMinutes = 0;
  List<String> completedLessons = [];
  Map<String, double> quizScores = {};
  String userName = '';
  bool isLoading = true;

  ProgressController(this.db);

  Future<void> loadForUser(AppUser user) async {
    isLoading = true;
    notifyListeners();

    signsLearned = 0;
    streak = 0;
    totalTimeMinutes = 0;
    completedLessons = [];
    quizScores = {};
    userName = '';

    final progress = await db.getUserProgress(user.id);
    if (progress != null) {
      signsLearned = progress.signsLearned;
      streak = progress.currentStreak;
      totalTimeMinutes = progress.totalTimeMinutes;
      userName = user.fullName;
    } else {
      userName = user.fullName;
    }

    final lessonProgress = await db.getAllLessonProgress(user.id);
    completedLessons = lessonProgress
        .where((lp) => lp.completed)
        .map((lp) => lp.lessonId)
        .toList();

    // Best quiz score per category.
    final Map<String, double> scores = {};
    for (final cat in categories) {
      scores[cat.id] = await db.getBestQuizScore(user.id, cat.id);
    }
    quizScores = scores;

    isLoading = false;
    notifyListeners();
  }

  void clear() {
    signsLearned = 0;
    streak = 0;
    totalTimeMinutes = 0;
    completedLessons = [];
    quizScores = {};
    userName = '';
    isLoading = false;
    notifyListeners();
  }

  Future<void> addSignLearned(int userId) async {
    signsLearned += 1; // optimistic like the React version
    notifyListeners();
    await db.incrementSignsLearned(userId);
  }

  Future<void> completeLesson({
    required int userId,
    required String lessonId,
    required String categoryId,
  }) async {
    if (completedLessons.contains(lessonId)) {
      return;
    }

    completedLessons = [...completedLessons, lessonId];
    notifyListeners();

    final existing = await db.getLessonProgress(userId, lessonId);
    if (existing == null) {
      await db.updateLessonProgress(
        userId: userId,
        lessonId: lessonId,
        categoryId: categoryId,
        watchTimeSeconds: 0,
      );
    }

    await db.completeLesson(userId, lessonId);
  }

  Future<void> updateQuizScore({
    required int userId,
    required String category,
    required double scorePercent,
  }) async {
    final current = quizScores[category] ?? 0;
    final best = scorePercent > current ? scorePercent : current;
    quizScores = {...quizScores, category: best};
    notifyListeners();

    await db.saveQuizResult(
      userId: userId,
      quizId: '${category}_quiz',
      categoryId: category,
      score: scorePercent,
      totalQuestions: 100,
      timeSpentSeconds: 0,
    );
  }
}

