import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_theme.dart';
import '../../home/screens/home_dashboard_screen.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_shared_widgets.dart';
import 'post_login_splash_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneOrEmailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _phoneOrEmailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String _normalizeIdentifier(String input) {
    final trimmed = input.trim();
    if (trimmed.contains('@')) {
      return trimmed.toLowerCase();
    }
    if (trimmed.startsWith('+')) {
      return trimmed;
    }
    final digitsOnly = trimmed.replaceAll(RegExp(r'\s+|-'), '');
    if (RegExp(r'^\d{10}$').hasMatch(digitsOnly)) {
      return '+1$digitsOnly';
    }
    return trimmed.toLowerCase().replaceFirst(RegExp(r'^@+'), '');
  }

  Future<void> _handleLogin() async {
    final rawInput = _phoneOrEmailController.text.trim();
    final password = _passwordController.text;

    if (rawInput.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter your phone/email and password.';
      });
      return;
    }

    final identifier = _normalizeIdentifier(rawInput);

    setState(() {
      _errorMessage = null;
      _isLoading = true;
    });

    try {
      final result = await _authService.login(
        emailOrPhone: identifier,
        password: password,
      );
      if (!mounted) return;

      final rawUsername = (result.user['username'] as String?)?.trim();
      final displayName =
      (result.user['name'] as String?)?.trim().isNotEmpty == true
          ? (result.user['name'] as String).trim()
          : ((rawUsername != null && rawUsername.isNotEmpty)
          ? rawUsername
          : 'Developer');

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
                    username: rawUsername,
                    token: result.token,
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
    final minHeight = MediaQuery.of(context).size.height -
        MediaQuery.of(context).padding.top -
        MediaQuery.of(context).padding.bottom;

    return AuthBackgroundWrapper(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight - 32),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 110),
                const Text(
                  'Login',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textDark,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 8),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF6E6E73),
                    ),
                    children: [
                      const TextSpan(text: "Don't have an account? "),
                      TextSpan(
                        text: 'sign up',
                        style: const TextStyle(
                          color: AppTheme.primaryPurple,
                          fontWeight: FontWeight.w700,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const SignupScreen(),
                              ),
                            );
                          },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                AuthErrorBanner(message: _errorMessage),
                AuthPillInput(
                  controller: _phoneOrEmailController,
                  hintText: 'Phone or email',
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        '+1',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF52525B),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 1,
                        height: 22,
                        color: AppTheme.borderGrey,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AuthPillInput(
                  controller: _passwordController,
                  hintText: 'Password',
                  obscureText: true,
                  showVisibilityToggle: true,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _handleLogin(),
                  prefixIcon: const Icon(
                    Icons.lock_outline_rounded,
                    size: 20,
                    color: AppTheme.hintGrey,
                  ),
                  suffixWidget: GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Password reset flow coming soon.'),
                        ),
                      );
                    },
                    child: const Text(
                      'FORGOT',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryPurple,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 34),
                AuthSubmitButton(
                  label: 'Login',
                  isLoading: _isLoading,
                  onPressed: _handleLogin,
                ),
                const Spacer(),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _SocialCircleButton(
                      bgColor: Colors.black,
                      icon: Icons.apple,
                      iconColor: Colors.white,
                      onTap: () {},
                    ),
                    const SizedBox(width: 18),
                    _SocialCircleButton(
                      bgColor: const Color(0xFF1877F2),
                      icon: Icons.facebook,
                      iconColor: Colors.white,
                      onTap: () {},
                    ),
                    const SizedBox(width: 18),
                    _SocialCircleButton(
                      bgColor: Colors.white,
                      borderColor: const Color(0xFFE4E4E7),
                      child: const Text(
                        'G',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFEA4335),
                        ),
                      ),
                      onTap: () {},
                    ),
                    const SizedBox(width: 18),
                    _SocialCircleButton(
                      bgColor: const Color(0xFF1DA1F2),
                      icon: Icons.code_rounded,
                      iconColor: Colors.white,
                      onTap: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SocialCircleButton extends StatelessWidget {
  final Color bgColor;
  final Color? borderColor;
  final IconData? icon;
  final Color? iconColor;
  final Widget? child;
  final VoidCallback onTap;

  const _SocialCircleButton({
    required this.bgColor,
    this.borderColor,
    this.icon,
    this.iconColor,
    this.child,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bgColor,
      shape: CircleBorder(
        side: borderColor != null
            ? BorderSide(color: borderColor!)
            : BorderSide.none,
      ),
      elevation: 3,
      shadowColor: Colors.black.withValues(alpha: 0.14),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 42,
          height: 42,
          child: Center(
            child: child ?? Icon(icon, color: iconColor, size: 21),
          ),
        ),
      ),
    );
  }
}