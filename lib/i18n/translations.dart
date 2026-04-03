enum AppLanguage { en, am }

class AppTranslations {
  static const Map<String, String> _en = {
    'home': 'Home',
    'lessons': 'Lessons',
    'dictionary': 'Dictionary',
    'profile': 'Profile',
    'continueLesson': 'Continue Learning',
    'dailyGoal': 'signs today - keep going!',
    'quickCategories': 'Quick Categories',
    'practiceQuiz': 'Practice Quiz of the Day',
    'greetings': 'Greetings',
    'family': 'Family',
    'food': 'Food',
    'shopping': 'Shopping',
    'emergency': 'Emergency',
    'numbers': 'Numbers',
    'alphabet': 'Alphabet',
    'search': 'Search signs...',
    'progress': 'Your Progress',
    'achievements': 'Achievements',
    'settings': 'Settings',
    'community': 'Community Events',
    'startLesson': 'Start Lesson',
    'watchVideo': 'Watch Video',
    'takeQuiz': 'Take Quiz',
    'complete': 'Complete',
    'locked': 'Locked',
    'signsLearned': 'Signs Learned',
    'streak': 'Day Streak',
    'totalTime': 'Total Time',
  };

  static const Map<String, String> _am = {
    'home': 'መነሻ',
    'lessons': 'ትምህርቶች',
    'dictionary': 'መዝገበ ቃላት',
    'profile': 'መገለጫ',
    'continueLesson': 'መማር ቀጥል',
    'dailyGoal': 'ምልክቶች ዛሬ - ቀጥል!',
    'quickCategories': 'ፈጣን ምድቦች',
    'practiceQuiz': 'የዕለት ልምድ ጥያቄ',
    'greetings': 'መልካም ሰላምታ',
    'family': 'ቤተሰብ',
    'food': 'ምግብ',
    'shopping': 'ገበያ',
    'emergency': 'አደጋ ጊዜ',
    'numbers': 'ቁጥሮች',
    'alphabet': 'ፊደላት',
    'search': 'ምልክቶችን ፈልግ...',
    'progress': 'እድገትዎ',
    'achievements': 'ስኬቶች',
    'settings': 'ቅንብሮች',
    'community': 'የማህበረሰብ ዝግጅቶች',
    'startLesson': 'ትምህርት ጀምር',
    'watchVideo': 'ቪዲዮ ይመልከቱ',
    'takeQuiz': 'ፈተና ውሰድ',
    'complete': 'ተጠናቅቋል',
    'locked': 'ተቆልፏል',
    'signsLearned': 'የተማሩ ምልክቶች',
    'streak': 'ተከታታይ ቀናት',
    'totalTime': 'ጠቅላላ ጊዜ',
  };

  static String t(AppLanguage language, String key) {
    switch (language) {
      case AppLanguage.am:
        return _am[key] ?? key;
      case AppLanguage.en:
      default:
        return _en[key] ?? key;
    }
  }
}

