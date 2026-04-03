import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../../data/models.dart';
import '../../i18n/translations.dart';

/// SQLite database mirroring `src/app/services/database.ts`.
class AppDatabase {
  static AppDatabase? _instance;
  final Database _db;

  AppDatabase._(this._db);

  static Future<AppDatabase> getInstance() async {
    if (_instance != null) return _instance!;

    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/miliketapp.db';
    final db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await _createSchema(db);
      },
    );

    _instance = AppDatabase._(db);
    return _instance!;
  }

  static Future<void> _createSchema(Database db) async {
    // Key/value store for session + onboarding flag.
    await db.execute('''
      CREATE TABLE IF NOT EXISTS kv_store (
        key TEXT PRIMARY KEY,
        value TEXT
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        fullName TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        lastLogin TEXT NOT NULL,
        preferredLanguage TEXT NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS user_progress (
        userId INTEGER PRIMARY KEY,
        signsLearned INTEGER NOT NULL,
        currentStreak INTEGER NOT NULL,
        longestStreak INTEGER NOT NULL,
        totalTimeMinutes INTEGER NOT NULL,
        lastActiveDate TEXT NOT NULL,
        level INTEGER NOT NULL,
        xp INTEGER NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS lesson_progress (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        lessonId TEXT NOT NULL,
        categoryId TEXT NOT NULL,
        completed INTEGER NOT NULL DEFAULT 0,
        completedAt TEXT NULL,
        watchTimeSeconds INTEGER NOT NULL DEFAULT 0,
        lastWatchedAt TEXT NOT NULL,
        UNIQUE(userId, lessonId)
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS quiz_results (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        quizId TEXT NOT NULL,
        categoryId TEXT NOT NULL,
        score REAL NOT NULL,
        totalQuestions INTEGER NOT NULL,
        completedAt TEXT NOT NULL,
        timeSpentSeconds INTEGER NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS achievements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        achievementId TEXT NOT NULL,
        achievementType TEXT NOT NULL,
        unlockedAt TEXT NOT NULL,
        UNIQUE(userId, achievementId, achievementType)
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS offline_content (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        contentId TEXT UNIQUE NOT NULL,
        contentType TEXT NOT NULL,
        url TEXT NOT NULL,
        localPath TEXT NOT NULL,
        downloadedAt TEXT NOT NULL,
        size INTEGER NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS dictionary_favorites (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        signId TEXT NOT NULL,
        addedAt TEXT NOT NULL,
        UNIQUE(userId, signId)
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS practice_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        signId TEXT NOT NULL,
        signName TEXT NOT NULL,
        averageAccuracy REAL NOT NULL,
        bestAccuracy REAL NOT NULL,
        attempts INTEGER NOT NULL,
        durationSeconds INTEGER NOT NULL,
        completedAt TEXT NOT NULL
      );
    ''');
  }

  Future<String?> getKv(String key) async {
    final rows = await _db.query(
      'kv_store',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['value'] as String?;
  }

  Future<void> setKv(String key, String value) async {
    await _db.insert(
      'kv_store',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> removeKv(String key) async {
    await _db.delete('kv_store', where: 'key = ?', whereArgs: [key]);
  }

  // ================= USER MANAGEMENT =================

  Future<AppUser?> getUserByEmail(String email) async {
    final rows = await _db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AppUser.fromMap(rows.first);
  }

  Future<AppUser?> getUserById(int userId) async {
    final rows = await _db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AppUser.fromMap(rows.first);
  }

  Future<void> _initializeUserProgress(int userId) async {
    final now = DateTime.now().toIso8601String();
    await _db.insert(
      'user_progress',
      {
        'userId': userId,
        'signsLearned': 0,
        'currentStreak': 0,
        'longestStreak': 0,
        'totalTimeMinutes': 0,
        'lastActiveDate': now,
        'level': 1,
        'xp': 0,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<AppUser?> createUser({
    required String email,
    required String password,
    required String fullName,
    required AppLanguage language,
  }) async {
    final existing = await getUserByEmail(email);
    if (existing != null) return null;

    final now = DateTime.now().toIso8601String();
    final userId = await _db.insert('users', {
      'email': email,
      'password': password,
      'fullName': fullName,
      'createdAt': now,
      'lastLogin': now,
      'preferredLanguage': language == AppLanguage.en ? 'en' : 'am',
    });

    // userId returned by insert is ROWID, so should be non-null
    final id = userId;
    await _initializeUserProgress(id);
    return getUserById(id);
  }

  Future<AppUser?> authenticateUser(String email, String password) async {
    final user = await getUserByEmail(email);
    if (user == null) return null;
    if (user.password != password) return null;

    await updateLastLogin(user.id);
    return getUserById(user.id);
  }

  Future<void> updateLastLogin(int userId) async {
    final now = DateTime.now().toIso8601String();
    await _db.update(
      'users',
      {'lastLogin': now},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<bool> updateUserProfile(int userId, String fullName, String email) async {
    final count = await _db.update(
      'users',
      {'fullName': fullName, 'email': email},
      where: 'id = ?',
      whereArgs: [userId],
    );
    return count > 0;
  }

  Future<bool> updateUserPassword(int userId, String newPassword) async {
    final count = await _db.update(
      'users',
      {'password': newPassword},
      where: 'id = ?',
      whereArgs: [userId],
    );
    return count > 0;
  }

  Future<bool> updateUserLanguage(int userId, AppLanguage language) async {
    final preferred = language == AppLanguage.en ? 'en' : 'am';
    final count = await _db.update(
      'users',
      {'preferredLanguage': preferred},
      where: 'id = ?',
      whereArgs: [userId],
    );
    return count > 0;
  }

  // ================= PROGRESS TRACKING =================

  Future<UserProgress?> getUserProgress(int userId) async {
    final rows = await _db.query(
      'user_progress',
      where: 'userId = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserProgress.fromMap(rows.first);
  }

  Future<void> incrementSignsLearned(int userId) async {
    await _db.rawUpdate('''
      UPDATE user_progress
      SET signsLearned = signsLearned + 1
      WHERE userId = ?
    ''', [userId]);
  }

  Future<void> addStudyTime(int userId, int minutes) async {
    final now = DateTime.now().toIso8601String();
    final progress = await getUserProgress(userId);
    final current = progress?.totalTimeMinutes ?? 0;
    final newTotal = current + minutes;
    await _db.update(
      'user_progress',
      {
        'totalTimeMinutes': newTotal,
        'lastActiveDate': now,
      },
      where: 'userId = ?',
      whereArgs: [userId],
    );
  }

  Future<void> updateStreak(int userId) async {
    final progress = await getUserProgress(userId);
    if (progress == null) return;

    final now = DateTime.now();
    final daysDiff = now.difference(progress.lastActiveDate).inDays;

    int newStreak = progress.currentStreak;
    if (daysDiff == 0) {
      return;
    } else if (daysDiff == 1) {
      newStreak = progress.currentStreak + 1;
    } else {
      newStreak = 1;
    }

    final longestStreak = newStreak > progress.longestStreak ? newStreak : progress.longestStreak;
    await _db.update(
      'user_progress',
      {
        'currentStreak': newStreak,
        'longestStreak': longestStreak,
        'lastActiveDate': now.toIso8601String(),
      },
      where: 'userId = ?',
      whereArgs: [userId],
    );
  }

  // ================= LESSON PROGRESS =================

  Future<LessonProgress?> getLessonProgress(int userId, String lessonId) async {
    final rows = await _db.query(
      'lesson_progress',
      where: 'userId = ? AND lessonId = ?',
      whereArgs: [userId, lessonId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return LessonProgress.fromMap(rows.first);
  }

  Future<List<LessonProgress>> getAllLessonProgress(int userId) async {
    final rows = await _db.query(
      'lesson_progress',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'lastWatchedAt DESC',
    );
    return rows.map(LessonProgress.fromMap).toList();
  }

  Future<void> updateLessonProgress({
    required int userId,
    required String lessonId,
    required String categoryId,
    required int watchTimeSeconds,
  }) async {
    final now = DateTime.now().toIso8601String();
    final existing = await getLessonProgress(userId, lessonId);
    if (existing != null) {
      await _db.update(
        'lesson_progress',
        {
          'watchTimeSeconds': watchTimeSeconds,
          'lastWatchedAt': now,
        },
        where: 'userId = ? AND lessonId = ?',
        whereArgs: [userId, lessonId],
      );
      return;
    }

    await _db.insert('lesson_progress', {
      'userId': userId,
      'lessonId': lessonId,
      'categoryId': categoryId,
      'completed': 0,
      'completedAt': null,
      'watchTimeSeconds': watchTimeSeconds,
      'lastWatchedAt': now,
    });
  }

  Future<void> completeLesson(int userId, String lessonId) async {
    final existing = await getLessonProgress(userId, lessonId);
    if (existing == null) return;
    final now = DateTime.now().toIso8601String();
    await _db.update(
      'lesson_progress',
      {
        'completed': 1,
        'completedAt': now,
      },
      where: 'userId = ? AND lessonId = ?',
      whereArgs: [userId, lessonId],
    );
  }

  // ================= QUIZ RESULTS =================

  Future<void> saveQuizResult({
    required int userId,
    required String quizId,
    required String categoryId,
    required double score,
    required int totalQuestions,
    required int timeSpentSeconds,
  }) async {
    final now = DateTime.now().toIso8601String();
    await _db.insert('quiz_results', {
      'userId': userId,
      'quizId': quizId,
      'categoryId': categoryId,
      'score': score,
      'totalQuestions': totalQuestions,
      'completedAt': now,
      'timeSpentSeconds': timeSpentSeconds,
    });
  }

  Future<double> getBestQuizScore(int userId, String categoryId) async {
    final rows = await _db.query(
      'quiz_results',
      where: 'userId = ? AND categoryId = ?',
      whereArgs: [userId, categoryId],
    );
    if (rows.isEmpty) return 0;

    double bestScore = 0;
    for (final row in rows) {
      final score = (row['score'] as num).toDouble();
      final total = row['totalQuestions'] as int;
      final percent = (score / total) * 100.0;
      if (percent > bestScore) bestScore = percent;
    }
    return bestScore.roundToDouble();
  }

  // ================= DICTIONARY FAVORITES =================

  Future<List<String>> getFavoriteSigns(int userId) async {
    final rows = await _db.query(
      'dictionary_favorites',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'addedAt DESC',
    );
    return rows.map((r) => r['signId'] as String).toList();
  }

  Future<bool> isFavoriteSign(int userId, String signId) async {
    final rows = await _db.query(
      'dictionary_favorites',
      where: 'userId = ? AND signId = ?',
      whereArgs: [userId, signId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<void> addFavoriteSign(int userId, String signId) async {
    final now = DateTime.now().toIso8601String();
    await _db.insert(
      'dictionary_favorites',
      {
        'userId': userId,
        'signId': signId,
        'addedAt': now,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> removeFavoriteSign(int userId, String signId) async {
    await _db.delete(
      'dictionary_favorites',
      where: 'userId = ? AND signId = ?',
      whereArgs: [userId, signId],
    );
  }

  // ================= OFFLINE CONTENT (VIDEOS) =================

  Future<void> saveOfflineContent({
    required String contentId,
    required String contentType, // 'video'
    required String url,
    required String localPath,
    required int sizeBytes,
  }) async {
    final now = DateTime.now().toIso8601String();

    // Upsert by contentId.
    final existing = await getOfflineContent(contentId);
    if (existing == null) {
      await _db.insert('offline_content', {
        'contentId': contentId,
        'contentType': contentType,
        'url': url,
        'localPath': localPath,
        'downloadedAt': now,
        'size': sizeBytes,
      });
      return;
    }

    await _db.update(
      'offline_content',
      {
        'contentType': contentType,
        'url': url,
        'localPath': localPath,
        'downloadedAt': now,
        'size': sizeBytes,
      },
      where: 'contentId = ?',
      whereArgs: [contentId],
    );
  }

  Future<Map<String, Object?>?> getOfflineContent(String contentId) async {
    final rows = await _db.query(
      'offline_content',
      where: 'contentId = ?',
      whereArgs: [contentId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first;
  }

  Future<void> deleteOfflineContent(String contentId) async {
    await _db.delete(
      'offline_content',
      where: 'contentId = ?',
      whereArgs: [contentId],
    );
  }
}

