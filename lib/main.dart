import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'data/school_store.dart';
import 'firebase_options.dart';

part 'screens/login_screen.dart';
part 'screens/student_admission_screen.dart';
part 'screens/school_models.dart';
part 'screens/school_dashboard.dart';
part 'screens/dashboard_screen.dart';
part 'screens/students_screen.dart';
part 'screens/teachers_screen.dart';
part 'screens/attendance_screen.dart';
part 'screens/module_screens.dart';
part 'screens/shared_components.dart';
part 'screens/fees_screen.dart';
part 'screens/exams_screen.dart';
part 'screens/certificates_screen.dart';
part 'screens/parents_screen.dart';
part 'screens/staff_screen.dart';
part 'screens/book_bank_screen.dart';
part 'screens/inventory_screen.dart';
part 'screens/expenses_screen.dart';
part 'screens/reports_screen.dart';
part 'screens/settings_screen.dart';
part 'screens/assistant_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  runApp(const SchoolApp());
}

class SchoolApp extends StatefulWidget {
  const SchoolApp({super.key, this.store});

  final SchoolStore? store;

  @override
  State<SchoolApp> createState() => _SchoolAppState();
}

class _SchoolAppState extends State<SchoolApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  final _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
  late final SchoolStore _store = widget.store ?? createDefaultSchoolStore();

  void _navigateToDashboard() {
    _navigatorKey.currentState!.pushReplacement<void, void>(
      PageRouteBuilder<void>(
        settings: const RouteSettings(name: '/dashboard'),
        pageBuilder: (context, animation, secondaryAnimation) =>
            SchoolDashboard(
              store: _store,
              onLogout: () {
                _logout();
              },
            ),
        transitionDuration: const Duration(milliseconds: 480),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curvedAnimation = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            key: const Key('dashboard-entry-transition'),
            opacity: curvedAnimation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.035),
                end: Offset.zero,
              ).animate(curvedAnimation),
              child: ScaleTransition(
                scale: Tween<double>(
                  begin: 0.98,
                  end: 1,
                ).animate(curvedAnimation),
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _signInWithDemo() async {
    if (Firebase.apps.isNotEmpty) {
      await FirebaseAuth.instance.signOut();
    }
    _navigateToDashboard();
  }

  Future<void> _signInWithFirebase(String email, String password) async {
    await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    _navigateToDashboard();
  }

  Future<void> _logout() async {
    try {
      if (Firebase.apps.isNotEmpty) {
        await FirebaseAuth.instance.signOut();
      }
    } on FirebaseAuthException catch (error) {
      _scaffoldMessengerKey.currentState?.showSnackBar(
        SnackBar(
          content: Text('Could not sign out: ${error.message ?? error.code}'),
        ),
      );
      return;
    }
    _navigatorKey.currentState?.pushReplacementNamed('/login');
  }

  @override
  Widget build(BuildContext context) {
    const seedColor = Color(0xFF0037B0);

    return MaterialApp(
      title: 'TaleemHub',
      debugShowCheckedModeBanner: false,
      navigatorKey: _navigatorKey,
      scaffoldMessengerKey: _scaffoldMessengerKey,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          primary: seedColor,
        ),
        scaffoldBackgroundColor: const Color(0xFFFAF8FF),
        useMaterial3: true,
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => LoginPage(
          onLogin: _signInWithDemo,
          onFirebaseLogin: Firebase.apps.isNotEmpty
              ? _signInWithFirebase
              : null,
        ),
        '/dashboard': (context) => SchoolDashboard(
          store: _store,
          onLogout: () {
            _logout();
          },
        ),
      },
    );
  }
}
