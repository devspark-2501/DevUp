import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_theme.dart';
import '../widgets/auth_shared_widgets.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _nameController = TextEditingController();
  final _emailOrPhoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailOrPhoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleSignup() {
    setState(() => _isLoading = true);
    // TODO: Connect to DevUp POST /api/auth/register
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AuthBackgroundWrapper(
      onBack: () => Navigator.of(context).pop(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Spacer(flex: 2),

            // "Create account" Heading
            const Text(
              'Create account',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: AppTheme.textDark,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),

            // "Already have an account? sign in"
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

            // "Name" Pill Input
            AuthPillInput(
              controller: _nameController,
              hintText: 'Name',
              keyboardType: TextInputType.name,
            ),
            const SizedBox(height: 16),

            // "Email or phone" Pill Input
            AuthPillInput(
              controller: _emailOrPhoneController,
              hintText: 'Email or phone',
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),

            // "Password" Pill Input
            AuthPillInput(
              controller: _passwordController,
              hintText: 'Password',
              obscureText: true,
            ),
            const SizedBox(height: 36),

            // Right-aligned "Sign up ->" button
            AuthSubmitButton(
              label: 'Sign up',
              isLoading: _isLoading,
              onPressed: _handleSignup,
            ),

            const Spacer(flex: 3),
          ],
        ),
      ),
    );
  }
}