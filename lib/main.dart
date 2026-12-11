import 'package:flutter/material.dart';
import 'data/app_settings.dart';
import 'data/auth_service.dart';
import 'theme/app_theme.dart';
import 'utils/ui_feedback.dart';
import 'screens/root_screen.dart';
import 'screens/auth/login_screen.dart';

const String kBackgroundImage = 'assets/bg/app_bg.png';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSettings.instance.load();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final auth = AuthService();

  @override
  void initState() {
    super.initState();
    auth.init();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WordNest',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      builder: (context, child) => TapFeedback(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
            ),
            Image.asset(
              kBackgroundImage,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
            child!,
          ],
        ),
      ),
      home: ListenableBuilder(
        listenable: auth,
        builder: (context, _) {
          if (auth.loading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (!auth.isLoggedIn) {
            return LoginScreen(auth: auth);
          }
          return RootScreen(key: ValueKey(auth.currentEmail), auth: auth);
        },
      ),
    );
  }
}

/// Реагує на короткі тапи по всьому додатку (скрол не рахується).
class TapFeedback extends StatefulWidget {
  final Widget child;
  const TapFeedback({super.key, required this.child});

  @override
  State<TapFeedback> createState() => _TapFeedbackState();
}

class _TapFeedbackState extends State<TapFeedback> {
  Offset? _downPos;
  DateTime? _downTime;

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (e) {
        _downPos = e.position;
        _downTime = DateTime.now();
      },
      onPointerUp: (e) {
        final p = _downPos;
        final t = _downTime;
        if (p == null || t == null) return;
        final moved = (e.position - p).distance;
        final ms = DateTime.now().difference(t).inMilliseconds;
        if (moved < 12 && ms < 350) {
          UiFeedback.tap();
        }
        _downPos = null;
        _downTime = null;
      },
      child: widget.child,
    );
  }
}