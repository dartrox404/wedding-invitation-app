import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Continuous falling rose petals + golden confetti.
/// Uses CustomPainter repaint listener — zero widget rebuilds.
class PetalField extends StatefulWidget {
  const PetalField({
    super.key,
    this.petalCount = 38,
    this.confettiCount = 16,
    this.active = true,
  });

  final int petalCount;
  final int confettiCount;
  final bool active;

  @override
  State<PetalField> createState() => _PetalFieldState();
}

class _PetalFieldState extends State<PetalField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final List<_Petal> _petals;
  final math.Random _rng = math.Random();
  DateTime? _last;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _petals = [
      for (var i = 0; i < widget.petalCount; i++) _newPetal(0),
      for (var i = 0; i < widget.confettiCount; i++) _newPetal(1),
    ];
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..addListener(_tick);
    if (widget.active) _start();
  }

  @override
  void didUpdateWidget(covariant PetalField old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) _start();
  }

  void _start() {
    if (_started) return;
    _started = true;
    _last = null;
    _ctrl.repeat();
  }

  _Petal _newPetal(int shape) {
    final colors = shape == 0
        ? const [Color(0xFFE8A0B5), Color(0xFFD27090), Color(0xFFF5C4D0)]
        : const [Color(0xFFD4AF37), Color(0xFFF5E1A4), Color(0xFFB8912B)];
    return _Petal(
      x: _rng.nextDouble(),
      y: _rng.nextDouble() * 1.2 - 0.1,
      speed: 0.06 + _rng.nextDouble() * 0.10,
      sway: 20 + _rng.nextDouble() * 40,
      swayPhase: _rng.nextDouble() * math.pi * 2,
      rotation: _rng.nextDouble() * math.pi * 2,
      rotationSpeed: (_rng.nextDouble() - 0.5) * 2,
      size: shape == 0 ? 8 + _rng.nextDouble() * 8 : 4 + _rng.nextDouble() * 4,
      color: colors[_rng.nextInt(colors.length)],
      shape: shape,
      swayDir: 0.8 + _rng.nextDouble() * 0.6,
    );
  }

  void _tick() {
    final now = DateTime.now();
    if (_last == null) {
      _last = now;
      return;
    }
    final dt = (now.difference(_last!).inMicroseconds / 1e6).clamp(0.0, 0.05);
    _last = now;
    for (final p in _petals) {
      p.y += p.speed * dt;
      p.swayPhase += p.swayDir * dt;
      p.rotation += p.rotationSpeed * dt;
      if (p.y > 1.15) {
        p.y = -0.15;
        p.x = _rng.nextDouble();
      }
    }
    // No setState() — painter listens to _ctrl directly.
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
        painter: _PetalPainter(petals: _petals, repaint: _ctrl),
        size: Size.infinite,
      ),
    );
  }
}

class _Petal {
  double x, y, speed, sway, swayPhase, rotation, rotationSpeed, size, swayDir;
  final Color color;
  final int shape;

  _Petal({
    required this.x,
    required this.y,
    required this.speed,
    required this.sway,
    required this.swayPhase,
    required this.rotation,
    required this.rotationSpeed,
    required this.size,
    required this.color,
    required this.shape,
    required this.swayDir,
  });
}

class _PetalPainter extends CustomPainter {
  _PetalPainter({required this.petals, required Listenable repaint})
    : super(repaint: repaint);
  final List<_Petal> petals;

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in petals) {
      final px = p.x * size.width + math.sin(p.swayPhase) * p.sway;
      final py = p.y * size.height;
      canvas.save();
      canvas.translate(px, py);
      canvas.rotate(p.rotation);
      final paint = Paint()..color = p.color;
      if (p.shape == 0) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size * 1.4,
            height: p.size,
          ),
          paint,
        );
      } else {
        canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _PetalPainter old) => false;
}
