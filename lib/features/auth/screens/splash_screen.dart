import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';

/// Splash screen — Atoms-style: full-screen warm amber gradient, big
/// serif "Flowva." wordmark whose "o" is an ink blob that grows a drip
/// and drops a droplet on a loop. Navigates to login after ~2.5s.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  double _opacity = 0.0;

  @override
  void initState() {
    super.initState();

    // Subtle fade-in of the whole wordmark block.
    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) {
        setState(() {
          _opacity = 1.0;
        });
      }
    });

    // Navigate to Login after 2.5 seconds.
    Timer(const Duration(milliseconds: 2500), () {
      if (mounted) {
        context.go('/auth/login');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFFFD968), // warm light amber (top)
                Color(0xFFFFBE3C), // amber (mid)
                Color(0xFFFF9E2C), // deep amber (bottom)
              ],
              stops: [0.0, 0.5, 1.0],
            ),
          ),
          child: Center(
            child: AnimatedOpacity(
              opacity: _opacity,
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOut,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Wordmark: "Fl" + dripping blob "o" + "va."
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: const [
                      Text('Fl', style: _wordmarkStyle),
                      DrippingO(),
                      Text('va.', style: _wordmarkStyle),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Work Together. Flow Better.',
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontStyle: FontStyle.italic,
                      fontSize: 16,
                      color: AppColors.ink.withValues(alpha: 0.7),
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
}

const TextStyle _wordmarkStyle = TextStyle(
  fontFamily: 'serif',
  fontSize: 64,
  height: 1.0,
  fontWeight: FontWeight.w600,
  color: AppColors.ink,
);

// ─────────────────────────────────────────────
// DrippingO — the "o" of Flowva as an ink blob
//
// Loop (~2.2s):
//   0–45%   a teardrop grows downward from the blob's bottom
//   45–75%  a droplet detaches, falls and fades
//   75–100% clean blob (pause)
// ─────────────────────────────────────────────

class DrippingO extends StatefulWidget {
  const DrippingO({super.key});

  @override
  State<DrippingO> createState() => _DrippingOState();
}

class _DrippingOState extends State<DrippingO>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            size: const Size(44, 74),
            painter: _DripPainter(
              progress: _controller.value,
              color: AppColors.ink,
            ),
          );
        },
      ),
    );
  }
}

class _DripPainter extends CustomPainter {
  final double progress;
  final Color color;

  const _DripPainter({required this.progress, required this.color});

  // Blob geometry: centre (22, 23), radius 21 → bottom edge at y = 44.
  static const double _cx = 22;
  static const double _cy = 23;
  static const double _r = 21;
  static const double _bottom = _cy + _r; // 44

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Main blob (the "o" body) — always drawn.
    canvas.drawCircle(const Offset(_cx, _cy), _r, paint);

    if (progress < 0.45) {
      // Phase 1: teardrop grows from the bottom of the blob.
      final p = Curves.easeOutCubic.transform(progress / 0.45);
      final len = 15.0 * p; // drip length below the blob
      if (len > 0.5) {
        final neckHalf = 5.5 - 1.5 * p; // neck narrows as it stretches
        final bulbR = 3.5 + 2.5 * p; // bulb swells
        final bulbCy = _bottom + len - bulbR;
        final topY = _bottom - 6; // overlap into the blob so it connects

        final path = Path()
          ..moveTo(_cx - neckHalf, topY)
          ..quadraticBezierTo(
            _cx - neckHalf * 0.8,
            _bottom + len * 0.55,
            _cx - bulbR,
            bulbCy,
          )
          ..quadraticBezierTo(
            _cx - bulbR,
            bulbCy + bulbR,
            _cx,
            bulbCy + bulbR,
          )
          ..quadraticBezierTo(
            _cx + bulbR,
            bulbCy + bulbR,
            _cx + bulbR,
            bulbCy,
          )
          ..quadraticBezierTo(
            _cx + neckHalf * 0.8,
            _bottom + len * 0.55,
            _cx + neckHalf,
            topY,
          )
          ..close();
        canvas.drawPath(path, paint);
      }
    } else if (progress < 0.75) {
      // Phase 2: droplet detaches, falls with gravity, shrinks + fades.
      final q = (progress - 0.45) / 0.30;
      final dy = 24.0 * q * q; // accelerating fall
      final cy = _bottom + 4 + dy;
      final r = 5.5 * (1 - 0.35 * q);
      final alpha = q < 0.7 ? 1.0 : 1.0 - (q - 0.7) / 0.3;
      final dropPaint = Paint()
        ..color = color.withValues(alpha: alpha.clamp(0.0, 1.0))
        ..style = PaintingStyle.fill
        ..isAntiAlias = true;
      canvas.drawCircle(Offset(_cx, cy), r, dropPaint);
    }
    // Phase 3 (75–100%): clean blob only — pause before the next loop.
  }

  @override
  bool shouldRepaint(_DripPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
