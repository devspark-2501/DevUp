import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_theme.dart';
import '../../home/screens/home_dashboard_screen.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_shared_widgets.dart';
import 'post_login_splash_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _nameController = TextEditingController();
  final _emailOrPhoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _usernameController = TextEditingController();
  final _authService = AuthService();

  int _step = 0; // 0 = Account info, 1 = Choose username
  bool _isLoading = false;
  bool _checkingUsername = false;
  bool? _isUsernameAvailable;
  String? _usernameStatus;
  String? _errorMessage;
  Timer? _debounce;
  String _lastCheckedValue = '';

  @override
  void initState() {
    super.initState();
    _usernameController.addListener(_onUsernameControllerChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _usernameController.removeListener(_onUsernameControllerChanged);
    _nameController.dispose();
    _emailOrPhoneController.dispose();
    _passwordController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  void _goToStep2() {
    final name = _nameController.text.trim();
    final contact = _emailOrPhoneController.text.trim();
    final password = _passwordController.text;

    if (name.isEmpty || contact.isEmpty || password.length < 6) {
      setState(() {
        _errorMessage =
        'Enter your name, email/phone, and a password (6+ chars).';
      });
      return;
    }

    setState(() {
      _errorMessage = null;
      _step = 1;
    });
  }

  void _onUsernameControllerChanged() {
    final currentText = _usernameController.text;
    if (currentText == _lastCheckedValue) return;
    _lastCheckedValue = currentText;

    _debounce?.cancel();
    final clean = currentText.trim().toLowerCase().replaceAll('@', '');
    if (clean.isEmpty) {
      setState(() {
        _checkingUsername = false;
        _isUsernameAvailable = null;
        _usernameStatus = null;
      });
      return;
    }

    if (clean.length < 3) {
      setState(() {
        _checkingUsername = false;
        _isUsernameAvailable = false;
        _usernameStatus = 'At least 3 characters (letters, numbers, . or _).';
      });
      return;
    }

    setState(() {
      _checkingUsername = true;
      _usernameStatus = 'Checking availability...';
      _isUsernameAvailable = null;
    });

    _debounce = Timer(const Duration(milliseconds: 450), () async {
      try {
        final res = await _authService.checkUsername(clean);
        if (!mounted) return;
        setState(() {
          _checkingUsername = false;
          _isUsernameAvailable = res['available'] == true;
          _usernameStatus = (res['message'] as String?) ?? '';
        });
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _checkingUsername = false;
          _isUsernameAvailable = false;
          _usernameStatus = 'Could not verify username.';
        });
      }
    });
  }

  Future<void> _handleSignup() async {
    final name = _nameController.text.trim();
    final contact = _emailOrPhoneController.text.trim();
    final password = _passwordController.text;
    final username =
    _usernameController.text.trim().toLowerCase().replaceAll('@', '');

    if (username.length < 3 || _isUsernameAvailable == false) {
      setState(() {
        _errorMessage = 'Please choose an available username first.';
      });
      return;
    }

    setState(() {
      _errorMessage = null;
      _isLoading = true;
    });

    try {
      final result = await _authService.register(
        name: name,
        emailOrPhone: contact,
        username: username,
        password: password,
      );
      if (!mounted) return;

      final displayName =
      (result.user['name'] as String?)?.trim().isNotEmpty == true
          ? result.user['name'] as String
          : name;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => PostLoginSplashScreen(
            userName: displayName,
            onFinished: (splashContext) {
              if (!splashContext.mounted) return;
              Navigator.of(splashContext).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => HomeDashboardScreen(
                    userName: displayName,
                    username: (result.user['username'] as String?) ?? username,
                    token: result.token,
                    initialIndex: 4,
                  ),
                ),
              );
            },
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthBackgroundWrapper(
      onBack: () {
        if (_step == 1) {
          setState(() {
            _step = 0;
            _errorMessage = null;
          });
        } else {
          Navigator.of(context).pop();
        }
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 92),
            Row(
              children: [
                _StepPill(label: 'Step 1', active: _step == 0, done: _step > 0),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    height: 3,
                    decoration: BoxDecoration(
                      color: _step > 0
                          ? AppTheme.primaryPurple
                          : AppTheme.borderGrey,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _StepPill(label: 'Step 2', active: _step == 1, done: false),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              _step == 0 ? 'Create account' : 'Pick a username',
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: AppTheme.textDark,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 8),
            if (_step == 0)
              RichText(
                text: TextSpan(
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF6E6E73),
                  ),
                  children: [
                    const TextSpan(text: 'Already have an account? '),
                    TextSpan(
                      text: 'sign in',
                      style: const TextStyle(
                        color: AppTheme.primaryPurple,
                        fontWeight: FontWeight.w700,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              )
            else
              const Text(
                'Others will find and message you using this unique handle.',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF6E6E73),
                ),
              ),
            const SizedBox(height: 26),
            AuthErrorBanner(message: _errorMessage),
            if (_step == 0) ...[
              AuthPillInput(
                controller: _nameController,
                hintText: 'Name',
                keyboardType: TextInputType.name,
                prefixIcon: const Icon(
                  Icons.person_outline_rounded,
                  size: 20,
                  color: AppTheme.hintGrey,
                ),
              ),
              const SizedBox(height: 16),
              AuthPillInput(
                controller: _emailOrPhoneController,
                hintText: 'Email or phone',
                keyboardType: TextInputType.emailAddress,
                prefixIcon: const Icon(
                  Icons.mail_outline_rounded,
                  size: 20,
                  color: AppTheme.hintGrey,
                ),
              ),
              const SizedBox(height: 16),
              AuthPillInput(
                controller: _passwordController,
                hintText: 'Password',
                obscureText: true,
                showVisibilityToggle: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _goToStep2(),
                prefixIcon: const Icon(
                  Icons.lock_outline_rounded,
                  size: 20,
                  color: AppTheme.hintGrey,
                ),
              ),
              const SizedBox(height: 34),
              AuthSubmitButton(
                label: 'Next: Choose Username',
                isLoading: false,
                onPressed: _goToStep2,
              ),
            ] else ...[
              AuthPillInput(
                controller: _usernameController,
                hintText: 'username (e.g. tanush_dev)',
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _handleSignup(),
                prefixIcon: const Text(
                  '@',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryPurple,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              if (_usernameStatus != null)
                Padding(
                  padding: const EdgeInsets.only(left: 14),
                  child: Row(
                    children: [
                      if (_checkingUsername)
                        const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      else
                        Icon(
                          _isUsernameAvailable == true
                              ? Icons.check_circle_rounded
                              : Icons.error_outline_rounded,
                          size: 16,
                          color: _isUsernameAvailable == true
                              ? const Color(0xFF16A34A)
                              : const Color(0xFFDC2626),
                        ),
                      const SizedBox(width: 8),
                      Text(
                        _usernameStatus!,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: _isUsernameAvailable == true
                              ? const Color(0xFF16A34A)
                              : const Color(0xFF6E6E73),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 30),
              AuthSubmitButton(
                label: 'Finish & Enter DevUp',
                isLoading: _isLoading,
                onPressed: _handleSignup,
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _StepPill extends StatelessWidget {
  final String label;
  final bool active;
  final bool done;

  const _StepPill({
    required this.label,
    required this.active,
    required this.done,
  });

  @override
  Widget build(BuildContext context) {
    final highlighted = active || done;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: highlighted
            ? AppTheme.primaryPurple
            : AppTheme.lavenderTop.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (done) ...[
            const Icon(Icons.check_rounded, size: 13, color: Colors.white),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: highlighted ? Colors.white : AppTheme.primaryPurple,
            ),
          ),
        ],
      ),
    );
  }
}