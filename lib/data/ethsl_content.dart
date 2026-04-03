class LessonCategory {
  final String id;
  final String title;
  final String titleAm;
  final String icon;
  final String description;
  final String colorHex;
  final int lessonsCount;

  const LessonCategory({
    required this.id,
    required this.title,
    required this.titleAm,
    required this.icon,
    required this.description,
    required this.colorHex,
    required this.lessonsCount,
  });

  String colorWithAlpha(int alphaHex) {
    // alphaHex: e.g. dd from `#RRGGBB` with hex alpha 0-ff -> `#AARRGGBB`
    final hex = colorHex.replaceFirst('#', '');
    return '#${alphaHex.toRadixString(16).padLeft(2, '0')}${hex.toUpperCase()}';
  }
}

class LessonSign {
  final String id;
  final String sign;
  final String signAm;
  final String videoUrl;
  final String thumbnail;

  const LessonSign({
    required this.id,
    required this.sign,
    required this.signAm,
    required this.videoUrl,
    required this.thumbnail,
  });
}

class QuizQuestion {
  final String id;
  final String type; // 'watchAndChoose' | 'chooseVideo'
  final String question;
  final String questionAm;

  // watchAndChoose fields
  final String? videoUrl;
  final String? correctAnswer;
  final List<String>? options;

  // chooseVideo fields
  final String? correctVideo;
  final List<String>? videos;

  const QuizQuestion({
    required this.id,
    required this.type,
    required this.question,
    required this.questionAm,
    this.videoUrl,
    this.correctAnswer,
    this.options,
    this.correctVideo,
    this.videos,
  });
}

// Categories (copied from `src/app/data/lessonsData.ts`)
const List<LessonCategory> categories = [
  LessonCategory(
    id: 'greetings',
    title: 'Greetings',
    titleAm: 'መልካም ሰላምታ',
    icon: '👋',
    colorHex: '#0F6A3C',
    description: 'Learn basic greetings in Ethiopian Sign Language',
    lessonsCount: 8,
  ),
  LessonCategory(
    id: 'family',
    title: 'Family',
    titleAm: 'ቤተሰብ',
    icon: '👨‍👩‍👧‍👦',
    colorHex: '#D11241',
    description: 'Family members and relationships',
    lessonsCount: 10,
  ),
  LessonCategory(
    id: 'food',
    title: 'Food',
    titleAm: 'ምግብ',
    icon: '🍽️',
    colorHex: '#FBC412',
    description: 'Ethiopian foods and dining',
    lessonsCount: 12,
  ),
  LessonCategory(
    id: 'shopping',
    title: 'Shopping',
    titleAm: 'ገበያ',
    icon: '🛒',
    colorHex: '#0F6A3C',
    description: 'Market and shopping vocabulary',
    lessonsCount: 9,
  ),
  LessonCategory(
    id: 'emergency',
    title: 'Emergency',
    titleAm: 'አደጋ ጊዜ',
    icon: '🚨',
    colorHex: '#D11241',
    description: 'Important emergency signs',
    lessonsCount: 6,
  ),
  LessonCategory(
    id: 'numbers',
    title: 'Numbers',
    titleAm: 'ቁጥሮች',
    icon: '🔢',
    colorHex: '#FBC412',
    description: 'Count from 1 to 100',
    lessonsCount: 5,
  ),
];

// Lessons (copied from `src/app/data/lessonsData.ts`)
const Map<String, List<LessonSign>> lessons = {
  'greetings': [
    LessonSign(id: 'g1', sign: 'Hello', signAm: 'ሰላም', videoUrl: 'https://example.com/hello.mp4', thumbnail: '👋'),
    LessonSign(id: 'g2', sign: 'Good morning', signAm: 'እንደምን አደሩ', videoUrl: 'https://example.com/good-morning.mp4', thumbnail: '🌅'),
    LessonSign(id: 'g3', sign: 'Good evening', signAm: 'እንደምን አመሹ', videoUrl: 'https://example.com/good-evening.mp4', thumbnail: '🌆'),
    LessonSign(id: 'g4', sign: 'How are you?', signAm: 'እንዴት ነህ?', videoUrl: 'https://example.com/how-are-you.mp4', thumbnail: '❓'),
    LessonSign(id: 'g5', sign: 'I am fine', signAm: 'ደህና ነኝ', videoUrl: 'https://example.com/fine.mp4', thumbnail: '😊'),
    LessonSign(id: 'g6', sign: 'Thank you', signAm: 'አመሰግናለሁ', videoUrl: 'https://example.com/thank-you.mp4', thumbnail: '🙏'),
    LessonSign(id: 'g7', sign: 'You are welcome', signAm: 'አይገባም', videoUrl: 'https://example.com/welcome.mp4', thumbnail: '😊'),
    LessonSign(id: 'g8', sign: 'Goodbye', signAm: 'ደህና ሁን', videoUrl: 'https://example.com/goodbye.mp4', thumbnail: '👋'),
  ],
  'family': [
    LessonSign(id: 'f1', sign: 'Mother', signAm: 'እናት', videoUrl: 'https://example.com/mother.mp4', thumbnail: '👩'),
    LessonSign(id: 'f2', sign: 'Father', signAm: 'አባት', videoUrl: 'https://example.com/father.mp4', thumbnail: '👨'),
    LessonSign(id: 'f3', sign: 'Sister', signAm: 'እህት', videoUrl: 'https://example.com/sister.mp4', thumbnail: '👧'),
    LessonSign(id: 'f4', sign: 'Brother', signAm: 'ወንድም', videoUrl: 'https://example.com/brother.mp4', thumbnail: '👦'),
    LessonSign(id: 'f5', sign: 'Grandmother', signAm: 'አያት', videoUrl: 'https://example.com/grandmother.mp4', thumbnail: '👵'),
    LessonSign(id: 'f6', sign: 'Grandfather', signAm: 'አያት', videoUrl: 'https://example.com/grandfather.mp4', thumbnail: '👴'),
    LessonSign(id: 'f7', sign: 'Child', signAm: 'ልጅ', videoUrl: 'https://example.com/child.mp4', thumbnail: '👶'),
    LessonSign(id: 'f8', sign: 'Family', signAm: 'ቤተሰብ', videoUrl: 'https://example.com/family.mp4', thumbnail: '👨‍👩‍👧‍👦'),
    LessonSign(id: 'f9', sign: 'Friend', signAm: 'ጓደኛ', videoUrl: 'https://example.com/friend.mp4', thumbnail: '👫'),
    LessonSign(id: 'f10', sign: 'Love', signAm: 'ፍቅር', videoUrl: 'https://example.com/love.mp4', thumbnail: '❤️'),
  ],
  'food': [
    LessonSign(id: 'fd1', sign: 'Injera', signAm: 'እንጀራ', videoUrl: 'https://example.com/injera.mp4', thumbnail: '🫓'),
    LessonSign(id: 'fd2', sign: 'Coffee', signAm: 'ቡና', videoUrl: 'https://example.com/coffee.mp4', thumbnail: '☕'),
    LessonSign(id: 'fd3', sign: 'Water', signAm: 'ውሃ', videoUrl: 'https://example.com/water.mp4', thumbnail: '💧'),
    LessonSign(id: 'fd4', sign: 'Bread', signAm: 'ዳቦ', videoUrl: 'https://example.com/bread.mp4', thumbnail: '🍞'),
    LessonSign(id: 'fd5', sign: 'Milk', signAm: 'ወተት', videoUrl: 'https://example.com/milk.mp4', thumbnail: '🥛'),
    LessonSign(id: 'fd6', sign: 'Eat', signAm: 'ብላ', videoUrl: 'https://example.com/eat.mp4', thumbnail: '🍴'),
    LessonSign(id: 'fd7', sign: 'Drink', signAm: 'ጠጣ', videoUrl: 'https://example.com/drink.mp4', thumbnail: '🥤'),
    LessonSign(id: 'fd8', sign: 'Hungry', signAm: 'ራብኝ', videoUrl: 'https://example.com/hungry.mp4', thumbnail: '😋'),
    LessonSign(id: 'fd9', sign: 'Doro Wat', signAm: 'ዶሮ ወጥ', videoUrl: 'https://example.com/doro-wat.mp4', thumbnail: '🍲'),
    LessonSign(id: 'fd10', sign: 'Teff', signAm: 'ጤፍ', videoUrl: 'https://example.com/teff.mp4', thumbnail: '🌾'),
    LessonSign(id: 'fd11', sign: 'Kitfo', signAm: 'ክትፎ', videoUrl: 'https://example.com/kitfo.mp4', thumbnail: '🥩'),
    LessonSign(id: 'fd12', sign: 'Tea', signAm: 'ሻይ', videoUrl: 'https://example.com/tea.mp4', thumbnail: '🍵'),
  ],
  'shopping': [
    LessonSign(id: 's1', sign: 'Market', signAm: 'ገበያ', videoUrl: 'https://example.com/market.mp4', thumbnail: '🏪'),
    LessonSign(id: 's2', sign: 'Money', signAm: 'ገንዘብ', videoUrl: 'https://example.com/money.mp4', thumbnail: '💰'),
    LessonSign(id: 's3', sign: 'Buy', signAm: 'ገዛ', videoUrl: 'https://example.com/buy.mp4', thumbnail: '🛍️'),
    LessonSign(id: 's4', sign: 'Sell', signAm: 'ሽጥ', videoUrl: 'https://example.com/sell.mp4', thumbnail: '💵'),
    LessonSign(id: 's5', sign: 'Price', signAm: 'ዋጋ', videoUrl: 'https://example.com/price.mp4', thumbnail: '🏷️'),
    LessonSign(id: 's6', sign: 'Expensive', signAm: 'ውድ', videoUrl: 'https://example.com/expensive.mp4', thumbnail: '💸'),
    LessonSign(id: 's7', sign: 'Cheap', signAm: 'ርካሽ', videoUrl: 'https://example.com/cheap.mp4', thumbnail: '💲'),
    LessonSign(id: 's8', sign: 'Clothes', signAm: 'ልብስ', videoUrl: 'https://example.com/clothes.mp4', thumbnail: '👔'),
    LessonSign(id: 's9', sign: 'Shoes', signAm: 'ጫማ', videoUrl: 'https://example.com/shoes.mp4', thumbnail: '👞'),
  ],
  'emergency': [
    LessonSign(id: 'e1', sign: 'Help', signAm: 'እርዳታ', videoUrl: 'https://example.com/help.mp4', thumbnail: '🆘'),
    LessonSign(id: 'e2', sign: 'Hospital', signAm: 'ሆስፒታል', videoUrl: 'https://example.com/hospital.mp4', thumbnail: '🏥'),
    LessonSign(id: 'e3', sign: 'Doctor', signAm: 'ዶክተር', videoUrl: 'https://example.com/doctor.mp4', thumbnail: '👨‍⚕️'),
    LessonSign(id: 'e4', sign: 'Police', signAm: 'ፖሊስ', videoUrl: 'https://example.com/police.mp4', thumbnail: '👮'),
    LessonSign(id: 'e5', sign: 'Danger', signAm: 'አደጋ', videoUrl: 'https://example.com/danger.mp4', thumbnail: '⚠️'),
    LessonSign(id: 'e6', sign: 'Emergency', signAm: 'አስቸኳይ', videoUrl: 'https://example.com/emergency.mp4', thumbnail: '🚨'),
  ],
  'numbers': [
    LessonSign(id: 'n1', sign: 'One', signAm: 'አንድ', videoUrl: 'https://example.com/one.mp4', thumbnail: '1️⃣'),
    LessonSign(id: 'n2', sign: 'Two', signAm: 'ሁለት', videoUrl: 'https://example.com/two.mp4', thumbnail: '2️⃣'),
    LessonSign(id: 'n3', sign: 'Three', signAm: 'ሶስት', videoUrl: 'https://example.com/three.mp4', thumbnail: '3️⃣'),
    LessonSign(id: 'n4', sign: 'Numbers 1-10', signAm: 'ቁጥሮች 1-10', videoUrl: 'https://example.com/numbers-1-10.mp4', thumbnail: '🔟'),
    LessonSign(id: 'n5', sign: 'Numbers 11-100', signAm: 'ቁጥሮች 11-100', videoUrl: 'https://example.com/numbers-11-100.mp4', thumbnail: '💯'),
  ],
};

// Quiz questions (copied from `src/app/data/quizData.ts`)
const Map<String, List<QuizQuestion>> quizQuestions = {
  'greetings': [
    QuizQuestion(
      id: 'q1',
      type: 'watchAndChoose',
      question: 'Watch the sign and choose the correct meaning',
      questionAm: 'ምልክቱን ተመልከቱ እና ትክክለኛውን ትርጉም ይምረጡ',
      videoUrl: 'https://example.com/hello.mp4',
      correctAnswer: 'Hello / ሰላም',
      options: ['Hello / ሰላም', 'Goodbye / ደህና ሁን', 'Thank you / አመሰግናለሁ', 'Sorry / ይቅርታ'],
    ),
    QuizQuestion(
      id: 'q2',
      type: 'watchAndChoose',
      question: 'Watch the sign and choose the correct meaning',
      questionAm: 'ምልክቱን ተመልከቱ እና ትክክለኛውን ትርጉም ይምረጡ',
      videoUrl: 'https://example.com/thank-you.mp4',
      correctAnswer: 'Thank you / አመሰግናለሁ',
      options: ['Hello / ሰላም', 'Thank you / አመሰግናለሁ', 'I am fine / ደህና ነኝ', 'Please / እባክህ'],
    ),
    QuizQuestion(
      id: 'q3',
      type: 'chooseVideo',
      question: 'Choose the correct sign for: How are you? / እንዴት ነህ?',
      questionAm: 'ለ እንዴት ነህ? ትክክለኛውን ምልክት ይምረጡ',
      correctVideo: 'https://example.com/how-are-you.mp4',
      videos: [
        'https://example.com/how-are-you.mp4',
        'https://example.com/hello.mp4',
        'https://example.com/goodbye.mp4',
        'https://example.com/thank-you.mp4',
      ],
    ),
  ],
  'family': [
    QuizQuestion(
      id: 'q1',
      type: 'watchAndChoose',
      question: 'Watch the sign and choose the correct meaning',
      questionAm: 'ምልክቱን ተመልከቱ እና ትክክለኛውን ትርጉም ይምረጡ',
      videoUrl: 'https://example.com/mother.mp4',
      correctAnswer: 'Mother / እናት',
      options: ['Mother / እናት', 'Father / አባት', 'Sister / እህት', 'Brother / ወንድም'],
    ),
    QuizQuestion(
      id: 'q2',
      type: 'watchAndChoose',
      question: 'Watch the sign and choose the correct meaning',
      questionAm: 'ምልክቱን ተመልከቱ እና ትክክለኛውን ትርጉም ይምረጡ',
      videoUrl: 'https://example.com/family.mp4',
      correctAnswer: 'Family / ቤተሰብ',
      options: ['Friend / ጓደኛ', 'Family / ቤተሰብ', 'Love / ፍቅር', 'Child / ልጅ'],
    ),
    QuizQuestion(
      id: 'q3',
      type: 'chooseVideo',
      question: 'Choose the correct sign for: Father / አባት',
      questionAm: 'ለ አባት ትክክለኛውን ምልክት ይምረጡ',
      correctVideo: 'https://example.com/father.mp4',
      videos: [
        'https://example.com/father.mp4',
        'https://example.com/mother.mp4',
        'https://example.com/brother.mp4',
        'https://example.com/grandfather.mp4',
      ],
    ),
  ],
  'food': [
    QuizQuestion(
      id: 'q1',
      type: 'watchAndChoose',
      question: 'Watch the sign and choose the correct meaning',
      questionAm: 'ምልክቱን ተመልከቱ እና ትክክለኛውን ትርጉም ይምረጡ',
      videoUrl: 'https://example.com/injera.mp4',
      correctAnswer: 'Injera / እንጀራ',
      options: ['Injera / እንጀራ', 'Bread / ዳቦ', 'Rice / ሩዝ', 'Kitfo / ክትፎ'],
    ),
    QuizQuestion(
      id: 'q2',
      type: 'watchAndChoose',
      question: 'Watch the sign and choose the correct meaning',
      questionAm: 'ምልክቱን ተመልከቱ እና ትክክለኛውን ትርጉም ይምረጡ',
      videoUrl: 'https://example.com/coffee.mp4',
      correctAnswer: 'Coffee / ቡና',
      options: ['Tea / ሻይ', 'Coffee / ቡና', 'Milk / ወተት', 'Water / ውሃ'],
    ),
    QuizQuestion(
      id: 'q3',
      type: 'chooseVideo',
      question: 'Choose the correct sign for: Water / ውሃ',
      questionAm: 'ለ ውሃ ትክክለኛውን ምልክት ይምረጡ',
      correctVideo: 'https://example.com/water.mp4',
      videos: [
        'https://example.com/water.mp4',
        'https://example.com/milk.mp4',
        'https://example.com/coffee.mp4',
        'https://example.com/tea.mp4',
      ],
    ),
  ],
  'shopping': [
    QuizQuestion(
      id: 'q1',
      type: 'watchAndChoose',
      question: 'Watch the sign and choose the correct meaning',
      questionAm: 'ምልክቱን ተመልከቱ እና ትክክለኛውን ትርጉም ይምረጡ',
      videoUrl: 'https://example.com/market.mp4',
      correctAnswer: 'Market / ገበያ',
      options: ['Market / ገበያ', 'School / ትምህርት ቤት', 'Hospital / ሆስፒታል', 'Home / ቤት'],
    ),
    QuizQuestion(
      id: 'q2',
      type: 'watchAndChoose',
      question: 'Watch the sign and choose the correct meaning',
      questionAm: 'ምልክቱን ተመልከቱ እና ትክክለኛውን ትርጉም ይምረጡ',
      videoUrl: 'https://example.com/money.mp4',
      correctAnswer: 'Money / ገንዘብ',
      options: ['Money / ገንዘብ', 'Price / ዋጋ', 'Buy / ገዛ', 'Sell / ሽጥ'],
    ),
  ],
  'emergency': [
    QuizQuestion(
      id: 'q1',
      type: 'watchAndChoose',
      question: 'Watch the sign and choose the correct meaning',
      questionAm: 'ምልክቱን ተመልከቱ እና ትክክለኛውን ትርጉም ይምረጡ',
      videoUrl: 'https://example.com/help.mp4',
      correctAnswer: 'Help / እርዳታ',
      options: ['Help / እርዳታ', 'Hospital / ሆስፒታል', 'Doctor / ዶክተር', 'Police / ፖሊስ'],
    ),
    QuizQuestion(
      id: 'q2',
      type: 'watchAndChoose',
      question: 'Watch the sign and choose the correct meaning',
      questionAm: 'ምልክቱን ተመልከቱ እና ትክክለኛውን ትርጉም ይምረጡ',
      videoUrl: 'https://example.com/hospital.mp4',
      correctAnswer: 'Hospital / ሆስፒታል',
      options: ['School / ትምህርት ቤት', 'Hospital / ሆስፒታል', 'Market / ገበያ', 'Home / ቤት'],
    ),
  ],
  'numbers': [
    QuizQuestion(
      id: 'q1',
      type: 'watchAndChoose',
      question: 'Watch the sign and choose the correct meaning',
      questionAm: 'ምልክቱን ተመልከቱ እና ትክክለኛውን ትርጉም ይምረጡ',
      videoUrl: 'https://example.com/one.mp4',
      correctAnswer: 'One / አንድ',
      options: ['One / አንድ', 'Two / ሁለት', 'Three / ሶስት', 'Four / አራት'],
    ),
  ],
};

