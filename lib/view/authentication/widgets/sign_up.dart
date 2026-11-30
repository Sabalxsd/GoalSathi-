import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../viewmodel/auth_viewmodel.dart';
import '../../dashboard/dashboard_screen.dart';

/// Mobile Goal Sathi authentication page connected to Firebase via AuthViewModel (MVVM Architecture).
class SignInPage extends StatefulWidget {
  const SignInPage({
    super.key,
    this.onSignIn,
    this.onSignUp,
    this.onResetPassword,
  });

  /// Optional callbacks if custom handling is needed; otherwise defaults to Firebase AuthViewModel.
  final Future<String?> Function(String identifier, String password)? onSignIn;
  final Future<String?> Function({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
  })? onSignUp;
  final Future<String?> Function(String identifier)? onResetPassword;

  @override
  State<SignInPage> createState() => _SignInPageState();
}

enum _AuthView { signIn, signUp, forgot }

class _SignInPageState extends State<SignInPage> {
  static const Color _cream = Color(0xFFF6F0E1);
  static const Color _deep = Color(0xFF06130B);
  static const Color _forest = Color(0xFF1F5C3B);
  static const Color _forest2 = Color(0xFF2F7D52);
  static const Color _coral = Color(0xFFFF6B5E);
  static const Color _coralLight = Color(0xFFFF9A8B);

  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _identifier = TextEditingController();
  final _password = TextEditingController();

  _AuthView _view = _AuthView.signIn;
  bool _obscurePassword = true;
  bool _lightMode = false;
  String? _localMessage;

  Color get _background => _lightMode ? _cream : _deep;
  Color get _foreground => _lightMode ? const Color(0xFF0E2A1B) : _cream;
  Color get _muted => _lightMode
      ? const Color(0xFF52665A)
      : _cream.withValues(alpha: .66);
  Color get _fieldFill =>
      _lightMode ? Colors.white.withValues(alpha: .78) : _deep.withValues(alpha: .65);
  Color get _line => _lightMode
      ? const Color(0xFF0E2A1B).withValues(alpha: .18)
      : _cream.withValues(alpha: .18);

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _phone.dispose();
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  void _switchView(_AuthView view) {
    final authVM = context.read<AuthViewModel>();
    authVM.clearMessages();
    setState(() {
      _view = view;
      _localMessage = null;
      _password.clear();
    });
    _formKey.currentState?.reset();
  }

  String? _required(String? value, String label) {
    if (value == null || value.trim().isEmpty) return 'Enter your $label';
    return null;
  }

  String? _emailValidator(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Enter your email address';
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$').hasMatch(v)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  String? _identifierValidator(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Enter your email or phone number';
    final emailOk = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$').hasMatch(v);
    final phoneOk = RegExp(r'^\+?\d[\d\s-]{5,16}$').hasMatch(v);
    if (!emailOk && !phoneOk) return 'Enter a valid email or phone number';
    return null;
  }

  String? _passwordValidator(String? value) {
    if ((value ?? '').length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _localMessage = null;
    });

    final authVM = context.read<AuthViewModel>();
    bool success = false;

    if (_view == _AuthView.signIn) {
      if (widget.onSignIn != null) {
        final err = await widget.onSignIn!(_identifier.text.trim(), _password.text);
        if (err != null) {
          setState(() => _localMessage = err);
          return;
        }
        success = true;
      } else {
        success = await authVM.signIn(
          identifier: _identifier.text.trim(),
          password: _password.text,
        );
      }
    } else if (_view == _AuthView.signUp) {
      if (widget.onSignUp != null) {
        final err = await widget.onSignUp!(
          firstName: _firstName.text.trim(),
          lastName: _lastName.text.trim(),
          email: _email.text.trim(),
          phone: _phone.text.trim(),
          password: _password.text,
        );
        if (err != null) {
          setState(() => _localMessage = err);
          return;
        }
        success = true;
      } else {
        success = await authVM.signUp(
          firstName: _firstName.text.trim(),
          lastName: _lastName.text.trim(),
          email: _email.text.trim(),
          phone: _phone.text.trim(),
          password: _password.text,
        );
      }
    } else {
      if (widget.onResetPassword != null) {
        final err = await widget.onResetPassword!(_identifier.text.trim());
        if (err != null) {
          setState(() => _localMessage = err);
          return;
        }
        success = true;
      } else {
        success = await authVM.resetPassword(_identifier.text.trim());
      }
    }

    if (!mounted) return;

    if (success && _view != _AuthView.forgot) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
      );
    }
  }

  InputDecoration _decoration(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: TextStyle(color: _muted, fontSize: 13),
      hintStyle: TextStyle(color: _muted.withValues(alpha: .7)),
      filled: true,
      fillColor: _fieldFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(color: _line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: _coral, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: _coral),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: _coral, width: 1.5),
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    String? hint,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      style: TextStyle(color: _foreground),
      validator: validator,
      decoration: _decoration(label, hint: hint),
    );
  }

  Widget _passwordField() {
    return TextFormField(
      controller: _password,
      obscureText: _obscurePassword,
      style: TextStyle(color: _foreground),
      validator: _passwordValidator,
      decoration: _decoration(
        'Password',
        hint: 'At least 6 characters',
      ).copyWith(
        counterText: '',
        suffixIcon: TextButton(
          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
          child: Text(
            _obscurePassword ? 'Show' : 'Hide',
            style: const TextStyle(color: _coralLight),
          ),
        ),
      ),
    );
  }

  Widget _primaryButton(String label, bool isLoading) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: isLoading ? null : _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: _coral,
          foregroundColor: _deep,
          disabledBackgroundColor: _coral.withValues(alpha: .65),
          elevation: 5,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: isLoading
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: _deep,
                ),
              )
            : Text(
                label,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
      ),
    );
  }

  Widget _switchLink(String text, String action, VoidCallback onTap) {
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        Text(text, style: TextStyle(color: _muted, fontSize: 14)),
        TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            foregroundColor: _coralLight,
            padding: const EdgeInsets.symmetric(horizontal: 5),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(action, style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }

  Widget _authForm() {
    final authVM = context.watch<AuthViewModel>();
    final isSignup = _view == _AuthView.signUp;
    final isForgot = _view == _AuthView.forgot;

    final displayMessage = _localMessage ??
        authVM.errorMessage ??
        authVM.successMessage;
    final isSuccess = displayMessage != null &&
        (displayMessage.contains('success') || displayMessage.startsWith('If an account'));

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            isSignup
                ? 'Create your account'
                : isForgot
                ? 'Reset your password'
                : 'Welcome back',
            style: TextStyle(
              color: _foreground,
              fontSize: 27,
              fontWeight: FontWeight.w800,
              letterSpacing: -.6,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            isSignup
                ? 'Start analysing teams, matches and tactics with Goal Sathi.'
                : isForgot
                ? 'Enter your email or phone number to receive reset instructions.'
                : 'Sign in to open your match reports and tactic boards.',
            style: TextStyle(color: _muted, fontSize: 14, height: 1.45),
          ),
          const SizedBox(height: 25),
          if (isSignup) ...[
            Row(
              children: [
                Expanded(
                  child: _textField(
                    controller: _firstName,
                    label: 'First name',
                    validator: (v) => _required(v, 'first name'),
                    textCapitalization: TextCapitalization.words,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _textField(
                    controller: _lastName,
                    label: 'Last name',
                    validator: (v) => _required(v, 'last name'),
                    textCapitalization: TextCapitalization.words,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            _textField(
              controller: _email,
              label: 'Email address',
              hint: 'you@example.com',
              keyboardType: TextInputType.emailAddress,
              validator: _emailValidator,
            ),
            const SizedBox(height: 15),
            _textField(
              controller: _phone,
              label: 'Phone number',
              hint: '98XXXXXXXX',
              keyboardType: TextInputType.phone,
              validator: (v) {
                final digits = (v ?? '').replaceAll(RegExp(r'[\s-]'), '');
                if (!RegExp(r'^\d{6,14}$').hasMatch(digits)) {
                  return 'Enter 6 to 14 digits';
                }
                return null;
              },
            ),
          ] else ...[
            _textField(
              controller: _identifier,
              label: 'Email or phone number',
              hint: 'you@example.com or 98XXXXXXXX',
              keyboardType: TextInputType.emailAddress,
              validator: _identifierValidator,
            ),
          ],
          if (!isForgot) ...[
            const SizedBox(height: 15),
            _passwordField(),
          ],
          if (_view == _AuthView.signIn)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => _switchView(_AuthView.forgot),
                child: const Text(
                  'Forgot password?',
                  style: TextStyle(color: _coralLight),
                ),
              ),
            )
          else
            const SizedBox(height: 18),
          if (displayMessage != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: (isSuccess ? _forest2 : _coral).withValues(alpha: .15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                displayMessage,
                style: TextStyle(
                  color: isSuccess ? _forest2 : _coralLight,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          _primaryButton(
            isSignup
                ? 'Create account'
                : isForgot
                ? 'Send reset instructions'
                : 'Sign in',
            authVM.isLoading,
          ),
          const SizedBox(height: 17),
          if (_view == _AuthView.signIn)
            _switchLink('New to Goal Sathi?', 'Create an account',
                () => _switchView(_AuthView.signUp))
          else if (_view == _AuthView.signUp)
            _switchLink('Already have an account?', 'Sign in',
                () => _switchView(_AuthView.signIn))
          else
            _switchLink('Remembered your password?', 'Back to sign in',
                () => _switchView(_AuthView.signIn)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: Stack(
        children: [
          Positioned(
            top: -115,
            left: -110,
            child: _glow(270, _forest.withValues(alpha: _lightMode ? .12 : .65)),
          ),
          Positioned(
            bottom: -130,
            right: -110,
            child: _glow(290, _coral.withValues(alpha: _lightMode ? .10 : .20)),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: IconButton(
                          tooltip: _lightMode ? 'Dark mode' : 'Light mode',
                          onPressed: () => setState(() => _lightMode = !_lightMode),
                          icon: Icon(
                            _lightMode ? Icons.dark_mode : Icons.light_mode,
                            color: _foreground,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Image.asset(
                        'assets/images/goal_sathi_logo.png',
                        width: 190,
                        height: 160,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => Column(
                          children: [
                            const Icon(Icons.sports_soccer, size: 62, color: _forest2),
                            Text(
                              'GoalSathi',
                              style: TextStyle(
                                color: _foreground,
                                fontSize: 30,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(23, 27, 23, 23),
                        decoration: BoxDecoration(
                          color: _lightMode
                              ? Colors.white.withValues(alpha: .78)
                              : _cream.withValues(alpha: .07),
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(color: _line),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: .22),
                              blurRadius: 35,
                              offset: const Offset(0, 18),
                            ),
                          ],
                        ),
                        child: _authForm(),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'TRACK. ANALYZE. IMPROVE.',
                        style: TextStyle(
                          color: _muted,
                          fontSize: 10,
                          letterSpacing: 2.1,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _glow(double size, Color color) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}
