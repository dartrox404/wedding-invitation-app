import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// One-shot golden spark burst that radiates from the screen center.
class ParticleBurst extends StatefulWidget {
  const ParticleBurst({super.key, this.onCompleted, this.particleCount = 44});

  final VoidCallback? onCompleted;
  final int particleCount;

  @override
  State<ParticleBurst> createState() => _ParticleBurstState();
}

class _ParticleBurstState extends State<ParticleBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final List<_Particle> _particles;
  final math.Random _rng = math.Random();

  @override
  void initState() {
    super.initState();
    _particles = List.generate(widget.particleCount, (_) {
      final angle = _rng.nextDouble() * math.pi * 2;
      final speed = 0.3 + _rng.nextDouble() * 0.7;
      return _Particle(
        angle: angle,
        speed: speed,
        size: 3 + _rng.nextDouble() * 5,
        color: const [
          Color(0xFFF5E1A4),
          Color(0xFFD4AF37),
          Color(0xFFFFD700),
          Color(0xFFFFFFFF),
        ][_rng.nextInt(4)],
        rotationSpeed: (_rng.nextDouble() - 0.5) * 8,
        shape: _rng.nextInt(2),
      );
    });
    _ctrl =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 1400),
        )..addStatusListener((s) {
          if (s == AnimationStatus.completed) widget.onCompleted?.call();
        });
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, _) => CustomPaint(
          painter: _BurstPainter(progress: _ctrl.value, particles: _particles),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _Particle {
  final double angle, speed, size, rotationSpeed;
  final Color color;
  final int shape;
  _Particle({
    required this.angle,
    required this.speed,
    required this.size,
    required this.color,
    required this.rotationSpeed,
    required this.shape,
  });
}

class _BurstPainter extends CustomPainter {
  _BurstPainter({required this.progress, required this.particles});
  final double progress;
  final List<_Particle> particles;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxDist = size.shortestSide * 0.75;
    final eased = Curves.easeOutCubic.transform(progress);
    final fade = (1.0 - progress).clamp(0.0, 1.0);

    for (final p in particles) {
      final dist = maxDist * p.speed * eased;
      final pos = Offset(
        center.dx + math.cos(p.angle) * dist,
        center.dy + math.sin(p.angle) * dist,
      );
      final paint = Paint()..color = p.color.withOpacity(fade);

      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(p.rotationSpeed * progress * math.pi);
      if (p.shape == 0) {
        canvas.drawCircle(Offset.zero, p.size * (1 - progress * 0.5), paint);
      } else {
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size * 1.6,
            height: p.size * 0.6,
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter old) => true;
}
