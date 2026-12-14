part of '../main.dart';

enum LoginRole { parent, student, teacher, admin }

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.onLogin, this.onFirebaseLogin});

  final Future<void> Function() onLogin;
  final Future<void> Function(String email, String password)? onFirebaseLogin;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  LoginRole _selectedRole = LoginRole.admin;
  bool _obscurePassword = true;
  bool _isSigningIn = false;
  String? _errorMessage;

  String get _identifierLabel => switch (_selectedRole) {
    LoginRole.parent => 'Email or Family ID',
    LoginRole.student => 'GR Number or Email',
    LoginRole.teacher => 'Staff ID or Email',
    LoginRole.admin => 'Admin Email or ID',
  };

  String get _identifierHint => switch (_selectedRole) {
    LoginRole.parent => 'parent@school.edu.pk or FAM-4419',
    LoginRole.student => 'GR-4419 or student@school.edu.pk',
    LoginRole.teacher => 'TCH-108 or teacher@school.edu.pk',
    LoginRole.admin => 'admin@school.edu.pk or admin',
  };

  String get _submitLabel => switch (_selectedRole) {
    LoginRole.parent => 'Sign in as Parent',
    LoginRole.student => 'Sign in as Student',
    LoginRole.teacher => 'Sign in as Teacher',
    LoginRole.admin => 'Sign in as Admin',
  };

  Future<void> _submit() async {
    if (_selectedRole == LoginRole.admin &&
        (_usernameController.text.trim() == 'admin' ||
            _usernameController.text.trim().toLowerCase() ==
                'admin@school.edu.pk') &&
        _passwordController.text == 'admin') {
      setState(() {
        _errorMessage = null;
        _isSigningIn = true;
      });
      try {
        await widget.onLogin();
      } on FirebaseAuthException catch (error) {
        if (!mounted) return;
        setState(() => _errorMessage = _firebaseErrorMessage(error));
      } finally {
        if (mounted) setState(() => _isSigningIn = false);
      }
      return;
    }

    setState(() {
      _errorMessage = _selectedRole == LoginRole.admin
          ? 'Incorrect username or password.'
          : 'This demo currently supports Admin sign-in only.';
    });
  }

  Future<void> _submitWithFirebase() async {
    if (_selectedRole != LoginRole.admin) {
      setState(() {
        _errorMessage =
            'Firebase sign-in is available for Admin accounts only.';
      });
      return;
    }

    final signIn = widget.onFirebaseLogin;
    if (signIn == null) return;

    setState(() {
      _errorMessage = null;
      _isSigningIn = true;
    });
    try {
      await signIn(_usernameController.text.trim(), _passwordController.text);
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = _firebaseErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isSigningIn = false);
    }
  }

  String _firebaseErrorMessage(FirebaseAuthException error) =>
      switch (error.code) {
        'invalid-email' => 'Enter a valid email address.',
        'invalid-credential' ||
        'user-not-found' ||
        'wrong-password' => 'Email or password is incorrect.',
        'user-disabled' => 'This account has been disabled.',
        'too-many-requests' => 'Too many attempts. Try again later.',
        'network-request-failed' => 'Check your internet connection and retry.',
        'operation-not-allowed' =>
          'Enable Email/Password sign-in in Firebase Authentication.',
        _ => 'Firebase sign-in failed: ${error.message ?? error.code}',
      };

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFE9EDFF), Color(0xFFFFF8EE), Color(0xFFF4F7FF)],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: -90,
                left: -90,
                child: _ambientCircle(const Color(0xFF667EEA), 240),
              ),
              Positioned(
                right: -100,
                bottom: -100,
                child: _ambientCircle(const Color(0xFFF2A65A), 280),
              ),
              LayoutBuilder(
                builder: (context, constraints) => Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: 420,
                        minHeight: constraints.maxHeight - 24,
                      ),
                      child: Builder(
                        builder: (context) {
                          final compact = constraints.maxHeight < 860;
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildLoginHeader(
                                    colorScheme,
                                    compact: compact,
                                  ),
                                  SizedBox(height: compact ? 12 : 24),
                                  _buildRoleSelector(compact: compact),
                                  SizedBox(height: compact ? 10 : 16),
                                  _buildLoginForm(
                                    colorScheme,
                                    compact: compact,
                                  ),
                                ],
                              ),
                              if (!compact)
                                Padding(
                                  padding: const EdgeInsets.only(top: 24),
                                  child: _buildLoginFooter(),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ambientCircle(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withValues(alpha: 0.20), color.withValues(alpha: 0)],
        ),
      ),
    );
  }

  Widget _buildLoginHeader(ColorScheme colorScheme, {required bool compact}) {
    return Column(
      children: [
        Container(
          width: compact ? 54 : 68,
          height: compact ? 54 : 68,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF2457D6), Color(0xFF663EC5)],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF394FB5).withValues(alpha: 0.24),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.shield_outlined,
                size: compact ? 34 : 42,
                color: Colors.white,
              ),
              Icon(
                Icons.menu_book_rounded,
                size: compact ? 18 : 21,
                color: Colors.white,
              ),
              Positioned(
                top: compact ? 7 : 10,
                child: Icon(
                  Icons.circle,
                  size: compact ? 5 : 6,
                  color: const Color(0xFFFFC45B),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: compact ? 6 : 12),
        Text(
          'TaleemHub',
          textAlign: TextAlign.center,
          style:
              (compact
                      ? Theme.of(context).textTheme.titleLarge
                      : Theme.of(context).textTheme.headlineMedium)
                  ?.copyWith(
                    color: const Color(0xFF18254B),
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
        ),
        SizedBox(height: compact ? 2 : 4),
        Text(
          'Sign in to your school portal',
          textAlign: TextAlign.center,
          style:
              (compact
                      ? Theme.of(context).textTheme.bodySmall
                      : Theme.of(context).textTheme.bodyMedium)
                  ?.copyWith(color: const Color(0xFF434655)),
        ),
        if (!compact) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF0D8),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: const Color(0xFFFFD899)),
            ),
            child: const Text(
              'SCHOOL MANAGEMENT PORTAL',
              style: TextStyle(
                color: Color(0xFF8A5700),
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Color _roleColor(LoginRole role) => switch (role) {
    LoginRole.parent => const Color(0xFFD97706),
    LoginRole.student => const Color(0xFF6551C8),
    LoginRole.teacher => const Color(0xFF11836C),
    LoginRole.admin => const Color(0xFF2457D6),
  };

  Widget _buildRoleSelector({required bool compact}) {
    const roles = [
      (LoginRole.parent, 'Parent', Icons.family_restroom_rounded),
      (LoginRole.student, 'Student', Icons.school_rounded),
      (LoginRole.teacher, 'Teacher', Icons.co_present_rounded),
      (LoginRole.admin, 'Admin', Icons.admin_panel_settings_rounded),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Continue as',
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: const Color(0xFF434655)),
        ),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: compact ? 6 : 8,
          crossAxisSpacing: compact ? 6 : 8,
          childAspectRatio: compact ? 4.2 : 3.1,
          children: [
            for (final (role, label, icon) in roles)
              _roleButton(role, label, icon, compact: compact),
          ],
        ),
      ],
    );
  }

  Widget _roleButton(
    LoginRole role,
    String label,
    IconData icon, {
    required bool compact,
  }) {
    final selected = _selectedRole == role;
    final roleColor = _roleColor(role);

    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        key: Key('role-${role.name}'),
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() {
          _selectedRole = role;
          _errorMessage = null;
        }),
        child: Container(
          height: compact ? 40 : 48,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? roleColor : roleColor.withValues(alpha: 0.09),
            border: Border.all(color: roleColor.withValues(alpha: 0.55)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: selected ? Colors.white : roleColor),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected ? Colors.white : const Color(0xFF30354A),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoginForm(ColorScheme colorScheme, {required bool compact}) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFC4C5D7)),
    );
    final fieldFill = InputDecoration(
      filled: true,
      fillColor: const Color(0xFFF8F9FF),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
      ),
      contentPadding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 14,
        vertical: compact ? 9 : 13,
      ),
    );

    return Container(
      padding: EdgeInsets.all(compact ? 14 : 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Color(0xFFFCFCFF)],
        ),
        border: Border.all(color: const Color(0xFFD8DCF1)),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF334987).withValues(alpha: 0.10),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EDFF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.lock_person_rounded,
                  size: 19,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Secure sign in',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: const Color(0xFF18254B),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0D8),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'DEMO',
                  style: TextStyle(
                    color: Color(0xFF9A5A00),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 8 : 18),
          Text(
            _identifierLabel,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: const Color(0xFF1A1B23),
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: compact ? 3 : 6),
          TextField(
            key: const Key('login-username'),
            controller: _usernameController,
            textInputAction: TextInputAction.next,
            decoration: fieldFill.copyWith(
              hintText: _identifierHint,
              prefixIcon: const Icon(Icons.badge_outlined, size: 20),
            ),
          ),
          SizedBox(height: compact ? 8 : 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Password',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: const Color(0xFF1A1B23),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please contact your campus admin office.'),
                  ),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Forgot password?'),
              ),
            ],
          ),
          SizedBox(height: compact ? 3 : 6),
          TextField(
            key: const Key('login-password'),
            controller: _passwordController,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) {
              _submit();
            },
            decoration: fieldFill.copyWith(
              hintText: 'Enter your password',
              prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
              suffixIcon: IconButton(
                key: const Key('toggle-login-password'),
                tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 20,
                ),
              ),
            ),
          ),
          if (_errorMessage != null) ...[
            SizedBox(height: compact ? 8 : 14),
            Container(
              key: const Key('login-error'),
              padding: EdgeInsets.all(compact ? 9 : 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F2FE),
                border: Border.all(color: const Color(0xFFC4C5D7)),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    color: colorScheme.primary,
                    size: 19,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_errorMessage!)),
                ],
              ),
            ),
          ],
          SizedBox(height: compact ? 10 : 18),
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2457D6), Color(0xFF6047C7)],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF394FB5).withValues(alpha: 0.22),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: FilledButton.icon(
              key: const Key('login-button'),
              onPressed: _isSigningIn
                  ? null
                  : () {
                      _submit();
                    },
              icon: const Icon(Icons.login_rounded, size: 19),
              label: Text(_submitLabel),
              style: FilledButton.styleFrom(
                minimumSize: Size.fromHeight(compact ? 42 : 48),
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          if (widget.onFirebaseLogin != null) ...[
            SizedBox(height: compact ? 5 : 10),
            Text(
              'Use your Firebase admin email and password for cloud data.',
              textAlign: TextAlign.center,
              style:
                  (compact
                          ? Theme.of(context).textTheme.labelSmall
                          : Theme.of(context).textTheme.bodySmall)
                      ?.copyWith(color: const Color(0xFF434655)),
            ),
            SizedBox(height: compact ? 4 : 8),
            OutlinedButton.icon(
              key: const Key('firebase-login-button'),
              onPressed: _isSigningIn
                  ? null
                  : () {
                      _submitWithFirebase();
                    },
              icon: const Icon(Icons.cloud_done_outlined),
              label: Text(
                _isSigningIn ? 'Signing in...' : 'Sign in with Firebase',
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: Size.fromHeight(compact ? 40 : 48),
              ),
            ),
          ],
          SizedBox(height: compact ? 7 : 12),
          Text(
            'Demo admin login: admin / admin',
            textAlign: TextAlign.center,
            style:
                (compact
                        ? Theme.of(context).textTheme.labelSmall
                        : Theme.of(context).textTheme.bodySmall)
                    ?.copyWith(color: const Color(0xFF434655)),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginFooter() {
    return Column(
      children: [
        Text(
          'Need help signing in? Contact your campus admin office.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: const Color(0xFF434655)),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => showDialog<void>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Campus Helpdesk'),
              content: const Text(
                'Please contact your campus admin office for help signing in.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
          ),
          icon: const Icon(Icons.support_agent_rounded, size: 18),
          label: const Text('Campus Helpdesk'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF704600),
            backgroundColor: const Color(0xFFFFF0D8),
            side: const BorderSide(color: Color(0xFFFFD899)),
          ),
        ),
      ],
    );
  }
}
