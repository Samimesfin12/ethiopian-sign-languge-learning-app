class AppUser {
  final int id;
  final String email;
  final String password;
  final String fullName;
  final DateTime createdAt;
  final DateTime lastLogin;
  final String preferredLanguage; // 'en' | 'am'

  const AppUser({
    required this.id,
    required this.email,
    required this.password,
    required this.fullName,
    required this.createdAt,
    required this.lastLogin,
    required this.preferredLanguage,
  });

  factory AppUser.fromMap(Map<String, Object?> map) {
    return AppUser(
      id: map['id'] as int,
      email: map['email'] as String,
      password: map['password'] as String,
      fullName: map['fullName'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
      lastLogin: DateTime.parse(map['lastLogin'] as String),
      preferredLanguage: map['preferredLanguage'] as String,
    );
  }
}

class UserProgress {
  final int userId;
  final int signsLearned;
  final int currentStreak;
  final int longestStreak;
  final int totalTimeMinutes;
  final DateTime lastActiveDate;
  final int level;
  final int xp;

  const UserProgress({
    required this.userId,
    required this.signsLearned,
    required this.currentStreak,
    required this.longestStreak,
    required this.totalTimeMinutes,
    required this.lastActiveDate,
    required this.level,
    required this.xp,
  });

  factory UserProgress.fromMap(Map<String, Object?> map) {
    return UserProgress(
      userId: map['userId'] as int,
      signsLearned: map['signsLearned'] as int,
      currentStreak: map['currentStreak'] as int,
      longestStreak: map['longestStreak'] as int,
      totalTimeMinutes: map['totalTimeMinutes'] as int,
      lastActiveDate: DateTime.parse(map['lastActiveDate'] as String),
      level: map['level'] as int,
      xp: map['xp'] as int,
    );
  }
}

class LessonProgress {
  final int id;
  final int userId;
  final String lessonId;
  final String categoryId;
  final bool completed;
  final DateTime? completedAt;
  final int watchTimeSeconds;
  final DateTime lastWatchedAt;

  const LessonProgress({
    required this.id,
    required this.userId,
    required this.lessonId,
    required this.categoryId,
    required this.completed,
    required this.completedAt,
    required this.watchTimeSeconds,
    required this.lastWatchedAt,
  });

  factory LessonProgress.fromMap(Map<String, Object?> map) {
    return LessonProgress(
      id: map['id'] as int,
      userId: map['userId'] as int,
      lessonId: map['lessonId'] as String,
      categoryId: map['categoryId'] as String,
      completed: (map['completed'] as int) == 1,
      completedAt: map['completedAt'] == null
          ? null
          : DateTime.parse(map['completedAt'] as String),
      watchTimeSeconds: map['watchTimeSeconds'] as int,
      lastWatchedAt: DateTime.parse(map['lastWatchedAt'] as String),
    );
  }
}

class QuizResult {
  final int id;
  final int userId;
  final String quizId;
  final String categoryId;
  final double score;
  final int totalQuestions;
  final DateTime completedAt;
  final int timeSpentSeconds;

  const QuizResult({
    required this.id,
    required this.userId,
    required this.quizId,
    required this.categoryId,
    required this.score,
    required this.totalQuestions,
    required this.completedAt,
    required this.timeSpentSeconds,
  });

  factory QuizResult.fromMap(Map<String, Object?> map) {
    return QuizResult(
      id: map['id'] as int,
      userId: map['userId'] as int,
      quizId: map['quizId'] as String,
      categoryId: map['categoryId'] as String,
      score: (map['score'] as num).toDouble(),
      totalQuestions: map['totalQuestions'] as int,
      completedAt: DateTime.parse(map['completedAt'] as String),
      timeSpentSeconds: map['timeSpentSeconds'] as int,
    );
  }
}

