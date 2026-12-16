import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_theme.dart';
import '../widgets/auth_shared_widgets.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneOrEmailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneOrEmailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    setState(() => _isLoading = true);
    // TODO: Connect to DevUp POST /api/auth/login or GitHub OAuth
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AuthBackgroundWrapper(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Spacer(flex: 3),

            // "Login" Heading
            const Text(
              'Login',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: AppTheme.textDark,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),

            // "Don't have an account? sign up"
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

            // "+1 |" Input
            AuthPillInput(
              controller: _phoneOrEmailController,
              hintText: '',
              keyboardType: TextInputType.phone,
              prefixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    '+1',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF6E6E73),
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

            // Password Input with Lock Icon & "FORGOT"
            AuthPillInput(
              controller: _passwordController,
              hintText: 'Password',
              obscureText: true,
              prefixIcon: const Icon(
                Icons.lock_outline_rounded,
                size: 20,
                color: AppTheme.hintGrey,
              ),
              suffixWidget: GestureDetector(
                onTap: () {
                  // TODO: Forgot password flow
                },
                child: const Text(
                  'FORGOT',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryPurple,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 36),

            // Right-aligned "Login ->" button
            AuthSubmitButton(
              label: 'Login',
              isLoading: _isLoading,
              onPressed: _handleLogin,
            ),

            const Spacer(flex: 2),

            // Bottom Social Auth Icons Row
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
                  borderColor: const Color(0xFFE0E0E0),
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
                // GitHub / Dev OAuth slot (or Twitter bird icon)
                _SocialCircleButton(
                  bgColor: const Color(0xFF1DA1F2),
                  icon: Icons.code_rounded,
                  iconColor: Colors.white,
                  onTap: () {
                    // Trigger GitHub OAuth for DevUp
                  },
                ),
              ],
            ),
            const SizedBox(height: 28),
          ],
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: bgColor,
          shape: BoxShape.circle,
          border: borderColor != null ? Border.all(color: borderColor!) : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: child ?? Icon(icon, color: iconColor, size: 22),
      ),
    );
  }
}