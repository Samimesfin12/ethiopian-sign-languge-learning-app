import 'package:flutter/foundation.dart';

import '../i18n/translations.dart';

class LanguageController extends ChangeNotifier {
  AppLanguage _language = AppLanguage.en;

  AppLanguage get language => _language;

  void setLanguage(AppLanguage language) {
    if (language == _language) return;
    _language = language;
    notifyListeners();
  }

  String t(String key) => AppTranslations.t(_language, key);
}

