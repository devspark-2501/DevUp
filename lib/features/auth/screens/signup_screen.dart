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
  final _authService = AuthService();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailOrPhoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignup() async {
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
      _isLoading = true;
    });

    try {
      final result = await _authService.register(
        name: name,
        emailOrPhone: contact,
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
    return AuthBackgroundWrapper(
      onBack: () => Navigator.of(context).pop(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 115),
            const Text(
              'Create account',
              style: TextStyle(
                fontSize: 32,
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
            ),
            const SizedBox(height: 28),
            AuthErrorBanner(message: _errorMessage),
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
              onSubmitted: (_) => _handleSignup(),
              prefixIcon: const Icon(
                Icons.lock_outline_rounded,
                size: 20,
                color: AppTheme.hintGrey,
              ),
            ),
            const SizedBox(height: 34),
            AuthSubmitButton(
              label: 'Sign up',
              isLoading: _isLoading,
              onPressed: _handleSignup,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}