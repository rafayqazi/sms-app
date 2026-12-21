import 'package:material_ui/material_ui.dart';

import 'data/school_store.dart';
import 'data/api_service.dart';
import 'data/api_school_store.dart';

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

void main() {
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
  final SmsApiService _api = SmsApiService();
  late final SchoolStore _store =
      widget.store ?? ApiSchoolStore(api: _api);

  void _navigateToDashboard() {
    _navigatorKey.currentState!.pushReplacement<void, void>(
      PageRouteBuilder<void>(
        settings: const RouteSettings(name: '/dashboard'),
        pageBuilder: (context, animation, secondaryAnimation) =>
            SchoolDashboard(
              store: _store,
              api: widget.store == null ? _api : null,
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

  Future<void> _signInWithApi(
    LoginRole role,
    String username,
    String password,
  ) async {
    if (role == LoginRole.student) {
      throw Exception('Student login is not available in the PHP mobile API.');
    }
    await _api.login(
      username: username,
      password: password,
      role: role.name,
    );
    _navigateToDashboard();
  }

  Future<void> _signInWithDemo() {
    _navigateToDashboard();
    return Future<void>.value();
  }

  void _logout() {
    _api.logout();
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
        '/login': (context) => LoginPage(
          onLogin: _signInWithDemo,
          onApiLogin: widget.store == null ? _signInWithApi : null,
          api: widget.store == null ? _api : null,
        ),
        '/dashboard': (context) => SchoolDashboard(
          store: _store,
          api: widget.store == null ? _api : null,
          onLogout: () {
            _logout();
          },
        ),
      },
    );
  }
}
