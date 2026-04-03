import 'package:flutter/foundation.dart';

import '../data/db/app_database.dart';
import '../data/models.dart';
import '../i18n/translations.dart';

class AuthController extends ChangeNotifier {
  final AppDatabase db;

  AppUser? _user;
  bool _isLoading = true;

  AuthController(this.db);

  AppUser? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;

  Future<void> restoreSession() async {
    _isLoading = true;
    notifyListeners();

    final savedUserId = await db.getKv('miliketapp_userId');
    if (savedUserId == null) {
      _user = null;
      _isLoading = false;
      notifyListeners();
      return;
    }

    final userId = int.tryParse(savedUserId);
    if (userId == null) {
      await db.removeKv('miliketapp_userId');
      _user = null;
      _isLoading = false;
      notifyListeners();
      return;
    }

    final restoredUser = await db.getUserById(userId);
    if (restoredUser == null) {
      await db.removeKv('miliketapp_userId');
      _user = null;
    } else {
      _user = restoredUser;
      await db.updateLastLogin(restoredUser.id);
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    final authenticatedUser = await db.authenticateUser(email, password);
    if (authenticatedUser == null) return false;

    _user = authenticatedUser;
    await db.setKv('miliketapp_userId', authenticatedUser.id.toString());
    notifyListeners();
    return true;
  }

  Future<bool> signup({
    required String email,
    required String password,
    required String fullName,
    AppLanguage language = AppLanguage.en,
  }) async {
    final newUser = await db.createUser(
      email: email,
      password: password,
      fullName: fullName,
      language: language,
    );
    if (newUser == null) return false;

    _user = newUser;
    await db.setKv('miliketapp_userId', newUser.id.toString());
    notifyListeners();
    return true;
  }

  void logout() {
    _user = null;
    db.removeKv('miliketapp_userId');
    notifyListeners();
  }

  Future<bool> updateProfile(String fullName, String email) async {
    final user = _user;
    if (user == null) return false;

    final ok = await db.updateUserProfile(user.id, fullName, email);
    if (!ok) return false;

    final updated = await db.getUserById(user.id);
    if (updated != null) _user = updated;
    notifyListeners();
    return true;
  }

  Future<bool> updatePassword(String newPassword) async {
    final user = _user;
    if (user == null) return false;

    final ok = await db.updateUserPassword(user.id, newPassword);
    if (!ok) return false;

    final updated = await db.getUserById(user.id);
    if (updated != null) _user = updated;
    notifyListeners();
    return true;
  }

  Future<bool> updateLanguage(AppLanguage language) async {
    final user = _user;
    if (user == null) return false;

    final ok = await db.updateUserLanguage(user.id, language);
    if (!ok) return false;

    final updated = await db.getUserById(user.id);
    if (updated != null) _user = updated;
    notifyListeners();
    return true;
  }
}

