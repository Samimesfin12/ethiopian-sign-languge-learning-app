import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_colors.dart';
import '../../data/ethsl_content.dart';
import '../../state/auth_controller.dart';
import '../../state/language_controller.dart';
import 'home_screen.dart';
import 'lessons_screen.dart';
import 'dictionary_screen.dart';
import 'profile_screen.dart';
import 'lesson_detail_screen.dart';
import 'video_player_screen.dart';
import 'quiz_screen.dart';
import 'ai_practice_coming_soon_screen.dart';
import 'edit_profile_screen.dart';

class MainScaffold extends StatefulWidget {
  final VoidCallback onLogout;

  const MainScaffold({super.key, required this.onLogout});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _tabIndex = 0;

  void _setTab(int index) {
    if (_tabIndex == index) return;
    setState(() => _tabIndex = index);
  }

  Future<void> _startQuiz(BuildContext context, String categoryId) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => QuizScreen(categoryId: categoryId),
      ),
    );

    if (result == true) {
      setState(() => _tabIndex = 0);
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  void _openLessonDetail(LessonCategory category) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LessonDetailScreen(
          category: category,
          onSelectVideo: (cat, sign) => _openVideoPlayer(category: cat, sign: sign),
        ),
      ),
    );
  }

  void _openVideoPlayer({required LessonCategory category, required LessonSign sign}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VideoPlayerScreen(
          category: category,
          sign: sign,
          onStartQuiz: (catId) => _startQuiz(context, catId),
          onStartAIPractice: () async {
            await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const AiPracticeComingSoonScreen(),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        top: false,
        child: _tabIndex == 0
            ? HomeScreen(
                onSelectLesson: (c) => _openLessonDetail(c),
                onStartQuiz: (catId) {
                  _startQuiz(context, catId);
                },
                onOpenSettings: () => _setTab(3),
              )
            : _tabIndex == 1
                ? LessonsScreen(onSelectLesson: (c) => _openLessonDetail(c))
                : _tabIndex == 2
                    ? DictionaryScreen(
                        onSelectVideo: (category, sign) => _openVideoPlayer(category: category, sign: sign),
                      )
                    : ProfileScreen(
                        onLogout: () {
                          context.read<AuthController>().logout();
                          widget.onLogout();
                        },
                        onEditProfile: () {
                          Navigator.of(context).push(MaterialPageRoute(builder: (_) => const EditProfileScreen()));
                        },
                      ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _tabIndex,
        onTap: (i) => _setTab(i),
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.primaryGreen,
        unselectedItemColor: AppColors.textDark,
        items: [
          const BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
          const BottomNavigationBarItem(icon: Icon(Icons.menu_book_outlined), label: 'Lessons'),
          const BottomNavigationBarItem(icon: Icon(Icons.search_outlined), label: 'Dictionary'),
          const BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}

