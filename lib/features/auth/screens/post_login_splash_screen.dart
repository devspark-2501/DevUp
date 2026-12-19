import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/constants/app_theme.dart';
import '../widgets/auth_shared_widgets.dart';

class PostLoginSplashScreen extends StatefulWidget {
  final String userName;
  final VoidCallback? onFinished;

  const PostLoginSplashScreen({
    super.key,
    required this.userName,
    this.onFinished,
  });

  @override
  State<PostLoginSplashScreen> createState() => _PostLoginSplashScreenState();
}

class _PostLoginSplashScreenState extends State<PostLoginSplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _orbitController;
  late final AnimationController _progressController;

  int _stepIndex = 0;
  Timer? _stepTimer;
  Timer? _doneTimer;

  static const List<String> _steps = [
    '> authenticating developer session...',
    '> syncing profile with devup db...',
    '> warming up real-time socket bridge...',
    '> launching devup workspace...',
  ];

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat(reverse: true);

    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    // 4.5-second total dynamic sequence
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4500),
    )..forward();

    _stepTimer = Timer.periodic(const Duration(milliseconds: 1100), (timer) {
      if (!mounted) return;
      if (_stepIndex < _steps.length - 1) {
        setState(() => _stepIndex++);
      }
    });

    _doneTimer = Timer(const Duration(milliseconds: 4500), () {
      if (!mounted) return;
      if (widget.onFinished != null) {
        widget.onFinished!();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Welcome to DevUp, ${widget.userName}!')),
        );
      }
    });
  }

  @override
  void dispose() {
    _stepTimer?.cancel();
    _doneTimer?.cancel();
    _pulseController.dispose();
    _orbitController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pulseAnim = Tween<double>(begin: 0.94, end: 1.06).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    return AuthBackgroundWrapper(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated DevUp Core Orb + Orbit Ring
              SizedBox(
                width: 148,
                height: 148,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    RotationTransition(
                      turns: _orbitController,
                      child: Container(
                        width: 144,
                        height: 144,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppTheme.primaryPurple.withValues(alpha: 0.28),
                            width: 2,
                          ),
                        ),
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: Container(
                            width: 12,
                            height: 12,
                            margin: const EdgeInsets.only(top: 2),
                            decoration: const BoxDecoration(
                              color: AppTheme.primaryPurple,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                    ),
                    ScaleTransition(
                      scale: pulseAnim,
                      child: Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF9B6BFF),
                              AppTheme.primaryPurple,
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primaryPurple.withValues(alpha: 0.35),
                              blurRadius: 24,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            '</>',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              Text(
                'Hey, ${widget.userName}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textDark,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 10),

              // Staged terminal-style status line
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Text(
                  _steps[_stepIndex],
                  key: ValueKey<int>(_stepIndex),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryPurple,
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Smooth 4.5s progress bar
              AnimatedBuilder(
                animation: _progressController,
                builder: (context, _) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: LinearProgressIndicator(
                      value: _progressController.value,
                      minHeight: 6,
                      backgroundColor: AppTheme.lavenderTop.withValues(alpha: 0.45),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppTheme.primaryPurple,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}