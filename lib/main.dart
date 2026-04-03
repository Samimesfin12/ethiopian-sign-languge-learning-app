import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/app_theme.dart';
import 'data/db/app_database.dart';
import 'state/auth_controller.dart';
import 'state/language_controller.dart';
import 'state/progress_controller.dart';
import 'services/offline_video_prefetcher.dart';
import 'ui/screens/login_screen.dart';
import 'ui/screens/main_scaffold.dart';
import 'ui/screens/onboarding_screen.dart';
import 'ui/screens/splash_screen.dart';

enum _GateRoute { splash, login, onboarding, main }

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final db = await AppDatabase.getInstance();

  runApp(
    MultiProvider(
      providers: [
        Provider<AppDatabase>.value(value: db),
        ChangeNotifierProvider(create: (_) => AuthController(db)),
        ChangeNotifierProvider(create: (_) => ProgressController(db)),
        ChangeNotifierProvider(create: (_) => LanguageController()),
      ],
      child: const _MilikaApp(),
    ),
  );
}

class _MilikaApp extends StatefulWidget {
  const _MilikaApp();

  @override
  State<_MilikaApp> createState() => _MilikaAppState();
}

class _MilikaAppState extends State<_MilikaApp> {
  _GateRoute _route = _GateRoute.splash;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _bootstrap();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    final auth = context.read<AuthController>();
    final progress = context.read<ProgressController>();
    final db = context.read<AppDatabase>();

    await auth.restoreSession();
    final savedHasSeenOnboarding = await db.getKv('hasSeenOnboarding');
    final hasSeenOnboarding = savedHasSeenOnboarding == 'true';

    await Future<void>.delayed(const Duration(milliseconds: 2500));
    if (!mounted) return;

    final user = auth.user;
    if (user == null) {
      setState(() => _route = _GateRoute.login);
      return;
    }

    await progress.loadForUser(user);
    if (!mounted) return;
    setState(
      () =>
          _route = hasSeenOnboarding ? _GateRoute.main : _GateRoute.onboarding,
    );
  }

  Future<void> _afterLogin() async {
    final auth = context.read<AuthController>();
    final progress = context.read<ProgressController>();
    final db = context.read<AppDatabase>();

    final user = auth.user;
    if (user == null) {
      if (!mounted) return;
      setState(() => _route = _GateRoute.login);
      return;
    }

    await progress.loadForUser(user);

    final savedHasSeenOnboarding = await db.getKv('hasSeenOnboarding');
    final hasSeenOnboarding = savedHasSeenOnboarding == 'true';

    if (!mounted) return;
    setState(
      () =>
          _route = hasSeenOnboarding ? _GateRoute.main : _GateRoute.onboarding,
    );
  }

  void _handleLogout() {
    final progress = context.read<ProgressController>();
    final db = context.read<AppDatabase>();
    progress.clear();
    db.removeKv('hasSeenOnboarding');
    setState(() => _route = _GateRoute.login);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.theme(),
      home: Builder(
        builder: (_) {
          switch (_route) {
            case _GateRoute.splash:
              return const SplashScreen();
            case _GateRoute.login:
              return LoginScreen(onAuthenticated: _afterLogin);
            case _GateRoute.onboarding:
              return OnboardingScreen(
                onComplete: () async {
                  final db = context.read<AppDatabase>();
                  await db.setKv('hasSeenOnboarding', 'true');
                  // Download all lesson videos once in the background.
                  // Playback still supports on-demand download if anything fails.
                  unawaited(() async {
                    final pref = OfflineVideoPrefetcher(db: db);
                    await pref.prefetchAllVideosOnce();
                  }());
                  await _afterLogin();
                },
              );
            case _GateRoute.main:
              return MainScaffold(onLogout: _handleLogout);
          }
        },
      ),
    );
  }
}
