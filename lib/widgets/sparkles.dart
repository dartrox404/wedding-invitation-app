import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Ambient floating golden sparkles for depth.
class Sparkles extends StatefulWidget {
  const Sparkles({super.key, this.count = 34});
  final int count;

  @override
  State<Sparkles> createState() => _SparklesState();
}

class _SparklesState extends State<Sparkles>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final List<_Sparkle> _sparkles;
  final math.Random _rng = math.Random();
  DateTime? _last;

  @override
  void initState() {
    super.initState();
    _sparkles = List.generate(widget.count, (_) {
      return _Sparkle(
        x: _rng.nextDouble(),
        y: _rng.nextDouble(),
        radius: 1 + _rng.nextDouble() * 2.5,
        speedY: 0.005 + _rng.nextDouble() * 0.02,
        speedX: (_rng.nextDouble() - 0.5) * 0.01,
        phase: _rng.nextDouble() * math.pi * 2,
        pulseSpeed: 1 + _rng.nextDouble() * 2,
      );
    });
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..addListener(_tick);
    _ctrl.repeat();
  }

  void _tick() {
    final now = DateTime.now();
    if (_last == null) {
      _last = now;
      return;
    }
    final dt = now.difference(_last!).inMicroseconds / 1e6;
    _last = now;
    for (final s in _sparkles) {
      s.y -= s.speedY * dt;
      s.x += s.speedX * dt;
      s.phase += s.pulseSpeed * dt;
      if (s.y < -0.05) {
        s.y = 1.05;
        s.x = _rng.nextDouble();
      }
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _SparklePainter(sparkles: _sparkles),
        size: Size.infinite,
      ),
    );
  }
}

class _Sparkle {
  double x, y, radius, speedY, speedX, phase, pulseSpeed;
  _Sparkle({
    required this.x,
    required this.y,
    required this.radius,
    required this.speedY,
    required this.speedX,
    required this.phase,
    required this.pulseSpeed,
  });
}

class _SparklePainter extends CustomPainter {
  _SparklePainter({required this.sparkles});
  final List<_Sparkle> sparkles;

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in sparkles) {
      final px = s.x * size.width;
      final py = s.y * size.height;
      final opacity = (0.3 + 0.7 * (0.5 + 0.5 * math.sin(s.phase))).clamp(
        0.0,
        1.0,
      );
      final paint = Paint()
        ..color = const Color(0xFFF5E1A4).withOpacity(opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
      canvas.drawCircle(Offset(px, py), s.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SparklePainter old) => true;
}
