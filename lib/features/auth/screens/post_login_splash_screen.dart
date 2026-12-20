import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/constants/app_theme.dart';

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
  static const int _totalMs = 4500;
  static const Color _lavender = Color(0xFF9B6BFF);

  late final AnimationController _master;
  late final AnimationController _ambient;
  late final List<_Droplet> _droplets;
  late final List<_Mote> _motes;
  bool _finishedCalled = false;

  // ---- Timeline helpers (fractions of 4.5s) ----
  static double _t(double sec) => sec / (_totalMs / 1000.0);

  late final Animation<double> _drop = CurvedAnimation(
    parent: _master,
    curve: Interval(_t(0.0), _t(0.9), curve: Curves.easeInCubic),
  );
  late final Animation<double> _impact = CurvedAnimation(
    parent: _master,
    curve: Interval(_t(0.9), _t(1.5), curve: Curves.easeOutCubic),
  );
  late final Animation<double> _burst = CurvedAnimation(
    parent: _master,
    curve: Interval(_t(0.9), _t(1.9), curve: Curves.easeOutCubic),
  );
  late final Animation<double> _flood = CurvedAnimation(
    parent: _master,
    curve: Interval(_t(1.3), _t(2.2), curve: Curves.easeInOutCubic),
  );
  late final Animation<double> _eyebrow = CurvedAnimation(
    parent: _master,
    curve: Interval(_t(2.2), _t(3.0), curve: Curves.easeOutBack),
  );
  late final Animation<double> _headline = CurvedAnimation(
    parent: _master,
    curve: Interval(_t(2.3), _t(3.5), curve: Curves.elasticOut),
  );
  late final Animation<double> _exit = CurvedAnimation(
    parent: _master,
    curve: Interval(_t(3.9), _t(4.5), curve: Curves.easeInCubic),
  );

  @override
  void initState() {
    super.initState();

    final rnd = math.Random(7);
    const count = 22;
    _droplets = List.generate(count, (i) {
      final base = (i / count) * math.pi * 2;
      return _Droplet(
        angle: base + (rnd.nextDouble() - 0.5) * 0.35,
        distance: 0.22 + rnd.nextDouble() * 0.38,
        size: 5 + rnd.nextDouble() * 13,
        lift: 0.05 + rnd.nextDouble() * 0.12,
        lavender: rnd.nextBool(),
        delay: rnd.nextDouble() * 0.12,
      );
    });
    _motes = List.generate(
      26,
          (i) => _Mote(
        x: rnd.nextDouble(),
        y: rnd.nextDouble(),
        size: 2 + rnd.nextDouble() * 4,
        speed: 0.4 + rnd.nextDouble() * 0.9,
        phase: rnd.nextDouble() * math.pi * 2,
      ),
    );

    _ambient = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    _master = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _totalMs),
    )..addStatusListener((status) {
      if (status == AnimationStatus.completed) _finish();
    });
    _master.forward();
  }

  void _finish() {
    if (_finishedCalled || !mounted) return;
    _finishedCalled = true;
    final cb = widget.onFinished;
    if (cb != null) {
      cb();
    } else {
      final messenger = ScaffoldMessenger.maybeOf(context);
      messenger?.showSnackBar(
        SnackBar(content: Text('Welcome to DevUp, ${widget.userName}!')),
      );
    }
  }

  @override
  void dispose() {
    _master.dispose();
    _ambient.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundWhite,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          return AnimatedBuilder(
            animation: Listenable.merge([_master, _ambient]),
            builder: (context, _) {
              final exitV = _exit.value;
              final exitScale = 1.0 + exitV * 0.08;
              final exitOpacity = (1.0 - exitV).clamp(0.0, 1.0);

              return Opacity(
                opacity: exitOpacity,
                child: Transform.scale(
                  scale: exitScale,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      RepaintBoundary(
                        child: CustomPaint(
                          size: size,
                          painter: _SplashPainter(
                            drop: _drop.value,
                            impact: _impact.value,
                            burst: _burst.value,
                            flood: _flood.value,
                            ambient: _ambient.value,
                            droplets: _droplets,
                            motes: _motes,
                          ),
                        ),
                      ),
                      _buildGreeting(size),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildGreeting(Size size) {
    final eb = _eyebrow.value.clamp(0.0, 1.5);
    final hl = _headline.value;
    if (_master.value < _t(2.2)) return const SizedBox.shrink();

    final shimmer = _ambient.value;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.scale(
              scale: eb.clamp(0.0, 1.3),
              child: Opacity(
                opacity: eb.clamp(0.0, 1.0),
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.35),
                      width: 1.2,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        '',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'WELCOME TO DEVUP',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Transform.scale(
              scale: hl.clamp(0.0, 1.35),
              child: Opacity(
                opacity: (hl * 1.6).clamp(0.0, 1.0),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: size.width - 56),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: ShaderMask(
                      blendMode: BlendMode.srcIn,
                      shaderCallback: (rect) {
                        final c = -0.4 + shimmer * 1.8;
                        return LinearGradient(
                          begin: Alignment(c - 0.5, -0.3),
                          end: Alignment(c + 0.5, 0.3),
                          colors: const [
                            Colors.white,
                            Colors.white,
                            AppTheme.lavenderTop,
                            Colors.white,
                            Colors.white,
                          ],
                          stops: const [0.0, 0.38, 0.5, 0.62, 1.0],
                        ).createShader(rect);
                      },
                      child: Text(
                        'Hey, ${widget.userName}!',
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 56,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1.5,
                          height: 1.05,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Data models
// ---------------------------------------------------------------------------

class _Droplet {
  final double angle;
  final double distance; // fraction of shortest side
  final double size;
  final double lift; // fraction of shortest side (arc height)
  final bool lavender;
  final double delay;

  const _Droplet({
    required this.angle,
    required this.distance,
    required this.size,
    required this.lift,
    required this.lavender,
    required this.delay,
  });
}

class _Mote {
  final double x;
  final double y;
  final double size;
  final double speed;
  final double phase;

  const _Mote({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.phase,
  });
}

// ---------------------------------------------------------------------------
// Painter
// ---------------------------------------------------------------------------

class _SplashPainter extends CustomPainter {
  final double drop;
  final double impact;
  final double burst;
  final double flood;
  final double ambient;
  final List<_Droplet> droplets;
  final List<_Mote> motes;

  static const Color _lavender = Color(0xFF9B6BFF);

  _SplashPainter({
    required this.drop,
    required this.impact,
    required this.burst,
    required this.flood,
    required this.ambient,
    required this.droplets,
    required this.motes,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final shortest = math.min(size.width, size.height);
    final blobR = shortest * 0.085;

    // Phase 1: falling blob (until impact begins)
    if (drop < 1.0 || impact == 0.0) {
      _paintFallingBlob(canvas, size, center, blobR);
    }

    // Phase 2: impact squash + shockwave
    if (impact > 0.0 && flood < 0.35) {
      _paintImpactBlob(canvas, center, blobR);
    }
    if (impact > 0.0 && impact < 1.0) {
      _paintShockwave(canvas, center, shortest);
    }

    // Droplets
    if (burst > 0.0 && burst < 1.0) {
      _paintDroplets(canvas, center, shortest);
    }

    // Phase 3: full-screen liquid flood
    if (flood > 0.0) {
      _paintFlood(canvas, size, center);
    }

    // Ambient floating motes once flooded
    if (flood > 0.92) {
      _paintMotes(canvas, size);
    }
  }

  // ---- Falling blob with teardrop stretch and trailing highlight ----
  void _paintFallingBlob(Canvas canvas, Size size, Offset center, double r) {
    final startY = -r * 4;
    final y = startY + (center.dy - startY) * drop;
    final speed = drop; // accelerating
    final stretch = 1.0 + 0.55 * speed;
    final narrow = 1.0 - 0.16 * speed;

    // Trailing streak
    final trailLen = r * (1.2 + 3.2 * speed);
    final trailRect = Rect.fromCenter(
      center: Offset(center.dx, y - trailLen * 0.55),
      width: r * 0.9 * narrow,
      height: trailLen,
    );
    final trailPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          _lavender.withValues(alpha: 0.0),
          _lavender.withValues(alpha: 0.45 * speed),
        ],
      ).createShader(trailRect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(trailRect, Radius.circular(r * 0.45)),
      trailPaint,
    );

    // Teardrop path
    final w = r * narrow;
    final hTop = r * stretch * 1.35;
    final hBot = r * 0.95;
    final path = Path()
      ..moveTo(center.dx, y - hTop)
      ..cubicTo(center.dx + w * 0.15, y - hTop * 0.55, center.dx + w * 1.05,
          y - hBot * 0.45, center.dx + w, y + hBot * 0.1)
      ..cubicTo(center.dx + w * 0.95, y + hBot * 0.85, center.dx + w * 0.4,
          y + hBot, center.dx, y + hBot)
      ..cubicTo(center.dx - w * 0.4, y + hBot, center.dx - w * 0.95,
          y + hBot * 0.85, center.dx - w, y + hBotFix(hBot))
      ..cubicTo(center.dx - w * 1.05, y - hBot * 0.45, center.dx - w * 0.15,
          y - hTop * 0.55, center.dx, y - hTop)
      ..close();

    // Glow
    canvas.drawPath(
      path,
      Paint()
        ..color = AppTheme.primaryPurple.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
    // Body
    final bounds = path.getBounds();
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_lavender, AppTheme.primaryPurple],
        ).createShader(bounds),
    );
    // Gloss highlight
    final hl = Rect.fromCenter(
      center: Offset(center.dx - w * 0.38, y - r * 0.15),
      width: w * 0.42,
      height: r * 0.95,
    );
    canvas.drawOval(
      hl,
      Paint()..color = Colors.white.withValues(alpha: 0.5),
    );
  }

  double hBotFix(double hBot) => hBot * 0.1;

  // ---- Squashed blob at impact ----
  void _paintImpactBlob(Canvas canvas, Offset center, double r) {
    final k = impact;
    // Quick squash then settle into the expanding flood
    final squash = math.sin(k * math.pi).clamp(0.0, 1.0);
    final sx = 1.0 + 1.1 * squash + 0.6 * k;
    final sy = 1.0 - 0.45 * squash;
    canvas.save();
    canvas.translate(center.dx, center.dy + r * (1 - sy) * 0.8);
    canvas.scale(sx, sy);
    final rect = Rect.fromCircle(center: Offset.zero, radius: r);
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..color = AppTheme.primaryPurple.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_lavender, AppTheme.primaryPurple],
        ).createShader(rect),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-r * 0.35, -r * 0.35),
        width: r * 0.7,
        height: r * 0.45,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.5),
    );
    canvas.restore();
  }

  // ---- Snappy shockwave ring ----
  void _paintShockwave(Canvas canvas, Offset center, double shortest) {
    final k = impact;
    final radius = shortest * (0.08 + 0.55 * k);
    final alpha = (1.0 - k).clamp(0.0, 1.0);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10 * (1.0 - k) + 1.5
        ..color = _lavender.withValues(alpha: 0.7 * alpha),
    );
    canvas.drawCircle(
      center,
      radius * 0.82,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * (1.0 - k) + 0.5
        ..color = AppTheme.primaryPurple.withValues(alpha: 0.45 * alpha),
    );
  }

  // ---- Radial droplet burst with gravity arc ----
  void _paintDroplets(Canvas canvas, Offset center, double shortest) {
    for (final d in droplets) {
      final local = ((burst - d.delay) / (1.0 - d.delay)).clamp(0.0, 1.0);
      if (local <= 0.0) continue;
      final eased = Curves.easeOutCubic.transform(local);
      final dist = d.distance * shortest * eased;
      final dx = math.cos(d.angle) * dist;
      // gravity arc: up first, then sag
      final arc = -d.lift * shortest * math.sin(local * math.pi) +
          0.10 * shortest * local * local;
      final dy = math.sin(d.angle) * dist * 0.85 + arc;
      final pos = center + Offset(dx, dy);

      final fade = (1.0 - Curves.easeInQuad.transform(local)).clamp(0.0, 1.0);
      final radius = d.size * (1.0 - 0.7 * local);
      if (radius <= 0.2) continue;

      final color = d.lavender ? _lavender : AppTheme.primaryPurple;
      canvas.drawCircle(
        pos,
        radius,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.35, -0.4),
            colors: [
              Colors.white.withValues(alpha: 0.85 * fade),
              color.withValues(alpha: fade),
              AppTheme.primaryPurple.withValues(alpha: fade),
            ],
            stops: const [0.0, 0.35, 1.0],
          ).createShader(Rect.fromCircle(center: pos, radius: radius)),
      );
    }
  }

  // ---- Organic wavy flood expanding to cover the whole screen ----
  void _paintFlood(Canvas canvas, Size size, Offset center) {
    final maxR =
        math.sqrt(size.width * size.width + size.height * size.height) * 0.62;
    final k = flood;
    final baseR = maxR * k;
    // wobble amplitude peaks mid-expansion, calms at the end (solid cover)
    final amp = maxR * 0.085 * math.sin(k * math.pi) + maxR * 0.004;
    final phase = ambient * math.pi * 2 * 3;

    const segments = 72;
    final pts = <Offset>[];
    for (var i = 0; i < segments; i++) {
      final a = (i / segments) * math.pi * 2;
      final wob = math.sin(a * 5 + phase) * 0.55 +
          math.sin(a * 9 - phase * 1.3) * 0.3 +
          math.sin(a * 3 + phase * 0.7) * 0.4;
      final r = baseR + amp * wob;
      pts.add(center + Offset(math.cos(a) * r, math.sin(a) * r));
    }

    // Smooth closed path via quadratic Beziers through midpoints
    final path = Path();
    final first = Offset.lerp(pts[0], pts[1], 0.5)!;
    path.moveTo(first.dx, first.dy);
    for (var i = 1; i <= segments; i++) {
      final p = pts[i % segments];
      final next = pts[(i + 1) % segments];
      final mid = Offset.lerp(p, next, 0.5)!;
      path.quadraticBezierTo(p.dx, p.dy, mid.dx, mid.dy);
    }
    path.close();

    final rect = Rect.fromCircle(center: center, radius: math.max(baseR, 1));
    final fullRect = Offset.zero & size;

    // soft outer glow while expanding
    if (k < 0.98) {
      canvas.drawPath(
        path,
        Paint()
          ..color = _lavender.withValues(alpha: 0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
      );
    }

    canvas.drawPath(
      path,
      Paint()
        ..shader = RadialGradient(
          center: Alignment.center,
          radius: 1.0,
          colors: const [_lavender, AppTheme.primaryPurple],
        ).createShader(k >= 0.98 ? fullRect : rect),
    );

    // Secondary trailing ripple edge for a splashy, layered look
    if (k < 0.97) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..color = Colors.white.withValues(alpha: 0.25 * (1.0 - k)),
      );
    }

    // Ensure edge-to-edge coverage at the end (no unpainted corners)
    if (k >= 0.97) {
      final t = ((k - 0.97) / 0.03).clamp(0.0, 1.0);
      canvas.drawRect(
        fullRect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_lavender, AppTheme.primaryPurple],
          ).createShader(fullRect)
          ..color = Colors.white.withValues(alpha: t),
      );
    }
  }

  // ---- Floating micro-particles on the purple field ----
  void _paintMotes(Canvas canvas, Size size) {
    final fadeIn = ((flood - 0.92) / 0.08).clamp(0.0, 1.0);
    final t = ambient * math.pi * 2;
    for (final m in motes) {
      final yShift = math.sin(t * m.speed + m.phase) * 0.5 + 0.5;
      final x = (m.x + 0.03 * math.sin(t * m.speed * 0.8 + m.phase)) *
          size.width;
      final y = ((m.y - ambient * m.speed * 0.6) % 1.0) * size.height;
      final twinkle = 0.25 + 0.55 * yShift;
      canvas.drawCircle(
        Offset(x, y),
        m.size,
        Paint()
          ..color = Colors.white.withValues(alpha: twinkle * 0.55 * fadeIn),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SplashPainter old) =>
      old.drop != drop ||
          old.impact != impact ||
          old.burst != burst ||
          old.flood != flood ||
          old.ambient != ambient;
}

// // hello my name is tanush mathur i code and edit stuff
// tbh idk what im doing rn with my life kinda confuse uk!!!!!!!!!1
// but anways this shall too pass soon!

