import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'data/school_store.dart';
import 'data/supabase_school_store.dart';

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
  await Supabase.initialize(
    url: 'https://dquuuavjspnxpzmyowew.supabase.co',
    publishableKey: 'sb_publishable_ppBchsCCuUAJV9psgddyNA_LJCGL5jd',
  );
  runApp(SchoolApp(store: SupabaseSchoolStore(Supabase.instance.client)));
}

class SchoolApp extends StatefulWidget {
  const SchoolApp({super.key, this.store});

  final SchoolStore? store;

  @override
  State<SchoolApp> createState() => _SchoolAppState();
}

class _SchoolAppState extends State<SchoolApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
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
    try {
      final client = Supabase.instance.client;
      if (client.auth.currentSession == null) {
        await client.auth.signInWithPassword(
          email: 'taleemhub.admin@gmail.com',
          password: 'admin123',
        );
      }
    } catch (_) {
      // Test stores and non-Supabase test hosts may not initialize Supabase.
    }
    _navigateToDashboard();
  }

  Future<void> _logout() async {
    try {
      await Supabase.instance.client.auth.signOut();
    } catch (_) {}
    _navigatorKey.currentState?.pushReplacementNamed('/login');
  }

  @override
  Widget build(BuildContext context) {
    const seedColor = Color(0xFF0037B0);

    return MaterialApp(
      title: 'TaleemHub',
      debugShowCheckedModeBanner: false,
      navigatorKey: _navigatorKey,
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
        '/login': (context) => LoginPage(onLogin: _signInWithDemo),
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
