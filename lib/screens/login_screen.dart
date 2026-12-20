part of '../main.dart';

enum LoginRole { admin, teacher, parent, student }

enum _LoginMethod { password, otp }

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.onLogin});

  final Future<void> Function() onLogin;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static const _primary = Color(0xFF00592F);
  static const _secondary = Color(0xFF4B41E1);
  static const _ink = Color(0xFF181D18);
  static const _mutedInk = Color(0xFF3F4940);
  static const _surface = Color(0xFFF6FBF3);
  static const _surfaceLow = Color(0xFFF0F5ED);
  static const _surfaceContainer = Color(0xFFEBEFE8);
  static const _outline = Color(0xFFBECABE);

  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  LoginRole _selectedRole = LoginRole.admin;
  _LoginMethod _selectedMethod = _LoginMethod.password;
  bool _obscurePassword = true;
  bool _isSigningIn = false;
  bool _rememberMe = true;
  bool _isUrdu = false;
  bool _showHelp = false;
  String? _errorMessage;

  String get _roleLabel => switch (_selectedRole) {
    LoginRole.parent => 'Parent Portal',
    LoginRole.student => 'Student Portal',
    LoginRole.teacher => 'Teacher Portal',
    LoginRole.admin => 'Admin Portal',
  };

  String get _roleSubtitle => switch (_selectedRole) {
    LoginRole.parent =>
      'Track attendance, fee vouchers, homework, and results.',
    LoginRole.student =>
      'Access your attendance, homework, and school results.',
    LoginRole.teacher =>
      'Mark attendance, upload exam marks, and manage classes.',
    LoginRole.admin =>
      'Authorized personnel only. Verify your identity to continue.',
  };

  String get _identifierLabel => switch (_selectedRole) {
    LoginRole.parent => 'Parent ID or Mobile Number',
    LoginRole.student => 'GR Number or Email',
    LoginRole.teacher => 'Teacher ID or Mobile',
    LoginRole.admin => 'Username or Staff ID',
  };

  String get _identifierHint => switch (_selectedRole) {
    LoginRole.parent => 'e.g. 0300-1234567',
    LoginRole.student => 'GR-4419 or student@school.edu.pk',
    LoginRole.teacher => 'e.g. TCH-104 or 03XX-XXXXXXX',
    LoginRole.admin => 'Enter admin username',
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

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        textTheme: theme.textTheme.apply(fontFamily: 'InstrumentSans'),
      ),
      child: Scaffold(
        backgroundColor: _surface,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxHeight < 680;
              return Center(
                child: SingleChildScrollView(
                  key: const Key('login-page-scroll-view'),
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: constraints.maxWidth < 380 ? 16 : 24,
                    vertical: compact ? 12 : 20,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: 460,
                      minHeight: constraints.maxHeight - (compact ? 24 : 40),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildUtilityBar(),
                            SizedBox(height: compact ? 14 : 22),
                            _buildBrand(compact: compact),
                            SizedBox(height: compact ? 14 : 24),
                            _buildRoleSelector(),
                            SizedBox(height: compact ? 12 : 20),
                            _buildLoginCard(compact: compact),
                            SizedBox(height: compact ? 12 : 20),
                            _buildSupportRow(),
                          ],
                        ),
                        Padding(
                          padding: EdgeInsets.only(top: compact ? 16 : 28),
                          child: _buildFooter(),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildUtilityBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _surfaceLow,
              border: Border.all(color: _outline.withValues(alpha: 0.6)),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Row(
              children: [
                Icon(Icons.verified_user_outlined, size: 15, color: _primary),
                SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'School Portal',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _mutedInk,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        OutlinedButton.icon(
          key: const Key('login-language-toggle'),
          onPressed: () => setState(() => _isUrdu = !_isUrdu),
          icon: const Icon(Icons.translate_rounded, size: 17),
          label: Text(_isUrdu ? 'اردو / EN' : 'EN / اردو'),
          style: OutlinedButton.styleFrom(
            foregroundColor: _secondary,
            backgroundColor: Colors.white,
            side: const BorderSide(color: _outline),
            minimumSize: const Size(0, 36),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            visualDensity: VisualDensity.compact,
          ),
        ),
      ],
    );
  }

  Widget _buildBrand({required bool compact}) {
    return Column(
      children: [
        Container(
          width: compact ? 64 : 88,
          height: compact ? 64 : 88,
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: _outline.withValues(alpha: 0.75)),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: _ink.withValues(alpha: 0.06),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const CustomPaint(painter: _SchoolCrestPainter()),
        ),
        SizedBox(height: compact ? 8 : 12),
        Text(
          _isUrdu ? 'خوش آمدید' : 'Welcome To',
          style: const TextStyle(
            color: _secondary,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'AR Software Solutions',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _ink,
            fontFamily: 'Alata',
            fontSize: compact ? 24 : 30,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'Aqsa Higher Secondary School • Management System',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _mutedInk,
            fontSize: compact ? 12 : 14,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildRoleSelector() {
    const roles = [
      (LoginRole.admin, 'Admin', Icons.admin_panel_settings_outlined),
      (LoginRole.teacher, 'Teacher', Icons.school_outlined),
      (LoginRole.parent, 'Parent', Icons.family_restroom_outlined),
      (LoginRole.student, 'Student', Icons.person_outline_rounded),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _surfaceContainer,
        border: Border.all(color: _outline.withValues(alpha: 0.6)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          for (final (role, label, icon) in roles)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: _roleButton(role, label, icon),
              ),
            ),
        ],
      ),
    );
  }

  Widget _roleButton(LoginRole role, String label, IconData icon) {
    final selected = _selectedRole == role;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          key: Key('role-${role.name}'),
          borderRadius: BorderRadius.circular(10),
          onTap: () => setState(() {
            _selectedRole = role;
            _selectedMethod = role == LoginRole.parent
                ? _LoginMethod.otp
                : _LoginMethod.password;
            _errorMessage = null;
          }),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: _ink.withValues(alpha: 0.08),
                        blurRadius: 4,
                      ),
                    ]
                  : null,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 17,
                    color: selected ? _secondary : _mutedInk,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    label,
                    style: TextStyle(
                      color: selected ? _secondary : _mutedInk,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginCard({required bool compact}) {
    return Container(
      padding: EdgeInsets.all(compact ? 16 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _outline.withValues(alpha: 0.75)),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _ink.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _isUrdu ? 'محفوظ لاگ ان' : 'Secure Login',
                  style: TextStyle(
                    color: _ink,
                    fontFamily: 'Alata',
                    fontSize: compact ? 20 : 23,
                    height: 1.2,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: _surfaceLow,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _roleLabel,
                  style: TextStyle(
                    color: _primary,
                    fontSize: compact ? 11 : 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _roleSubtitle,
            style: const TextStyle(
              color: _mutedInk,
              fontSize: 13,
              height: 1.45,
            ),
          ),
          SizedBox(height: compact ? 8 : 16),
          _buildMethodSelector(),
          SizedBox(height: compact ? 8 : 16),
          if (_selectedMethod == _LoginMethod.password)
            _buildPasswordForm(compact: compact)
          else
            _buildOtpForm(compact: compact),
          if (_errorMessage != null) ...[
            const SizedBox(height: 12),
            _buildNotice(_errorMessage!, key: const Key('login-error')),
          ],
          if (_showHelp) ...[
            const SizedBox(height: 12),
            _buildNotice(
              'Please contact the Aqsa School Admin Office to reset your password.',
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMethodSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _surfaceLow,
        border: Border.all(color: _outline.withValues(alpha: 0.55)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _methodButton(_LoginMethod.password, 'Password'),
          _methodButton(_LoginMethod.otp, 'Mobile OTP'),
        ],
      ),
    );
  }

  Widget _methodButton(_LoginMethod method, String label) {
    final selected = _selectedMethod == method;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Material(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            key: Key('login-method-${method.name}'),
            borderRadius: BorderRadius.circular(8),
            onTap: () => setState(() {
              _selectedMethod = method;
              _errorMessage = null;
            }),
            child: Container(
              constraints: const BoxConstraints(minHeight: 38),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: _ink.withValues(alpha: 0.07),
                          blurRadius: 3,
                        ),
                      ]
                    : null,
              ),
              child: Text(
                label,
                style: TextStyle(
                  color: selected ? _primary : _mutedInk,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordForm({required bool compact}) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: _outline.withValues(alpha: 0.9)),
    );
    InputDecoration decoration({
      required String hint,
      required IconData icon,
      Widget? suffixIcon,
    }) {
      return InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontFamily: 'InstrumentSans',
          color: _mutedInk,
          fontSize: 11,
          fontWeight: FontWeight.w400,
        ),
        prefixIcon: Icon(icon, size: 20, color: _mutedInk),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: _surfaceLow,
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: _secondary, width: 1.5),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: compact ? 12 : 16,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _fieldLabel(_identifierLabel),
        const SizedBox(height: 6),
        TextField(
          key: const Key('login-username'),
          controller: _usernameController,
          style: const TextStyle(
            fontFamily: 'InstrumentSans',
            fontSize: 14,
            color: _ink,
          ),
          textInputAction: TextInputAction.next,
          decoration: decoration(
            hint: _identifierHint,
            icon: Icons.badge_outlined,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _fieldLabel('Password')),
            TextButton(
              onPressed: () => setState(() => _showHelp = true),
              style: TextButton.styleFrom(
                foregroundColor: _secondary,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                minimumSize: const Size(0, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Forgot password?',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        TextField(
          key: const Key('login-password'),
          controller: _passwordController,
          style: const TextStyle(
            fontFamily: 'InstrumentSans',
            fontSize: 14,
            color: _ink,
          ),
          obscureText: _obscurePassword,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
          decoration: decoration(
            hint: 'Enter your password',
            icon: Icons.lock_outline_rounded,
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
        const SizedBox(height: 12),
        Row(
          children: [
            SizedBox(
              width: 32,
              height: 32,
              child: Checkbox(
                value: _rememberMe,
                activeColor: _primary,
                onChanged: (value) =>
                    setState(() => _rememberMe = value ?? false),
                visualDensity: VisualDensity.compact,
              ),
            ),
            const SizedBox(width: 4),
            const Text(
              'Keep me signed in',
              style: TextStyle(color: _mutedInk, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          key: const Key('login-button'),
          onPressed: _isSigningIn ? null : _submit,
          icon: const Icon(Icons.verified_user_outlined, size: 19),
          label: Text(_isUrdu ? 'سائن ان کریں' : 'Sign In'),
          style: FilledButton.styleFrom(
            minimumSize: Size.fromHeight(compact ? 46 : 48),
            backgroundColor: _primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOtpForm({required bool compact}) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: _outline.withValues(alpha: 0.9)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _fieldLabel('Registered Mobile Number'),
        const SizedBox(height: 6),
        TextField(
          key: const Key('login-phone'),
          controller: _phoneController,
          style: const TextStyle(
            fontFamily: 'InstrumentSans',
            fontSize: 14,
            color: _ink,
          ),
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            hintText: '03XX-XXXXXXX or +91 98XXX',
            hintStyle: const TextStyle(
              fontFamily: 'InstrumentSans',
              fontSize: 11,
              color: _mutedInk,
            ),
            prefixIcon: const Icon(Icons.smartphone_rounded, size: 20),
            filled: true,
            fillColor: _surfaceLow,
            border: border,
            enabledBorder: border,
            focusedBorder: border.copyWith(
              borderSide: const BorderSide(color: _secondary, width: 1.5),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16,
              vertical: compact ? 12 : 16,
            ),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'We will send a 4-digit code via SMS or WhatsApp',
          style: TextStyle(color: _mutedInk, fontSize: 11),
        ),
        const SizedBox(height: 16),
        FilledButton(
          key: const Key('send-login-otp'),
          onPressed: () => setState(
            () => _errorMessage =
                'Mobile OTP sign-in is not configured for this demo.',
          ),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            backgroundColor: _primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text(
            'Send Verification Code',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: _ink,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildNotice(String message, {Key? key}) {
    return Container(
      key: key,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: _surfaceLow,
        border: Border.all(color: _outline.withValues(alpha: 0.7)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, color: _secondary, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: _mutedInk,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupportRow() {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      children: [
        const Icon(Icons.support_agent_rounded, size: 18, color: _primary),
        const Text(
          'Trouble signing in?',
          style: TextStyle(color: _mutedInk, fontSize: 12),
        ),
        TextButton(
          onPressed: () => setState(() => _showHelp = true),
          style: TextButton.styleFrom(
            foregroundColor: _primary,
            padding: const EdgeInsets.symmetric(horizontal: 2),
            minimumSize: const Size(0, 36),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text(
            'Contact School Office',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _buildFooter() {
    return const Text(
      '© 2026 AR Software Solutions • Secure Build v3.0',
      textAlign: TextAlign.center,
      style: TextStyle(color: _mutedInk, fontSize: 11),
    );
  }
}

class _SchoolCrestPainter extends CustomPainter {
  const _SchoolCrestPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 64, size.height / 64);

    final green = Paint()
      ..color = const Color(0xFF00592F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    final purple = Paint()
      ..color = const Color(0xFF4B41E1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final paleGreen = Paint()
      ..color = const Color(0xFFF0F5ED)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(const Offset(32, 32), 29, green);
    canvas.drawCircle(const Offset(32, 32), 23, paleGreen);
    canvas.drawCircle(const Offset(32, 32), 23, purple);

    final shield = Path()
      ..moveTo(20, 22)
      ..lineTo(44, 22)
      ..lineTo(44, 35)
      ..cubicTo(44, 42.5, 32, 48, 32, 48)
      ..cubicTo(32, 48, 20, 42.5, 20, 35)
      ..close();
    canvas.drawPath(shield, Paint()..color = Colors.white);
    canvas.drawPath(shield, green..strokeWidth = 2);

    final book = Path()
      ..moveTo(25, 29)
      ..cubicTo(28, 27.5, 30.5, 27.5, 32, 29)
      ..cubicTo(33.5, 27.5, 36, 27.5, 39, 29)
      ..lineTo(39, 36)
      ..cubicTo(36, 34.5, 33.5, 34.5, 32, 36)
      ..cubicTo(30.5, 34.5, 28, 34.5, 25, 36)
      ..close();
    canvas.drawPath(book, Paint()..color = const Color(0xFF00592F));
    canvas.drawCircle(
      const Offset(32, 14),
      2,
      Paint()..color = const Color(0xFF4B41E1),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SchoolCrestPainter oldDelegate) => false;
}
