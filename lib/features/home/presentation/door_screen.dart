import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:wedding_app/app/colors.dart';
import 'package:wedding_app/core/routes/transitions.dart';
import 'package:wedding_app/widgets/monogram.dart';
import 'package:wedding_app/widgets/particle_burst.dart';

import 'invitation_screen.dart';

class DoorScreen extends StatefulWidget {
  const DoorScreen({super.key});

  @override
  State<DoorScreen> createState() => _DoorScreenState();
}

class _DoorScreenState extends State<DoorScreen> with TickerProviderStateMixin {
  late final AnimationController _doorCtrl;
  late final AnimationController _pulseCtrl;
  late final Animation<double> _doorCurve;

  bool _opening = false;
  bool _burst = false;

  @override
  void initState() {
    super.initState();
    _doorCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    );
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _doorCurve = CurvedAnimation(
      parent: _doorCtrl,
      curve: Curves.easeInOutCubic,
    );
  }

  Future<void> _open() async {
    if (_opening) return;
    setState(() {
      _opening = true;
      _burst = true; // 1.2 — particle burst starts
    });
    await _doorCtrl.forward();
    if (!mounted) return;
    await Future.delayed(const Duration(milliseconds: 80));
    if (!mounted) return;
    // 1.9 + 1.10 — Hero monogram + cinematic page transition
    Navigator.of(context)
        .pushReplacement(CinematicPageRoute(page: const InvitationScreen()));
  }

  @override
  void dispose() {
    _doorCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.plumDark,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _open,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1.5 — Breathing golden glow
            AnimatedBuilder(
              animation: Listenable.merge([_doorCurve, _pulseCtrl]),
              builder: (_, __) {
                final doorOpen = _doorCurve.value;
                final pulse =
                    0.5 + 0.5 * math.sin(_pulseCtrl.value * math.pi * 2);
                final glowOpacity =
                    (math.sin(doorOpen * math.pi).clamp(0.0, 1.0) * 0.85 +
                            pulse * 0.18)
                        .clamp(0.0, 1.0);
                return Opacity(
                  opacity: glowOpacity,
                  child: Transform.scale(
                    scale: 1.0 + pulse * 0.08,
                    child: const _Glow(),
                  ),
                );
              },
            ),

            // Doors
            AnimatedBuilder(
              animation: _doorCurve,
              builder: (_, __) {
                final angle = _doorCurve.value * (math.pi / 2) * 0.97;
                return Row(
                  children: [
                    Expanded(
                      child: Transform(
                        alignment: Alignment.centerLeft,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.0012)
                          ..rotateY(-angle),
                        child: const _DoorPanel(isLeft: true),
                      ),
                    ),
                    Expanded(
                      child: Transform(
                        alignment: Alignment.centerRight,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.0012)
                          ..rotateY(angle),
                        child: const _DoorPanel(isLeft: false),
                      ),
                    ),
                  ],
                );
              },
            ),

            // 1.9 — Hero monogram (source)
            Center(
              child: Hero(
                tag: 'hero-monogram',
                flightShuttleBuilder: monogramFlightShuttle,
                child: const Monogram(size: 42),
              ),
            ),

            // 1.2 — Particle burst
            if (_burst) const ParticleBurst(),

            // Hint
            AnimatedBuilder(
              animation: Listenable.merge([_doorCurve, _pulseCtrl]),
              builder: (_, __) {
                final t = _doorCurve.value;
                final hintOpacity =
                    ((1 - t * 4).clamp(0.0, 1.0)) *
                    (0.55 + 0.45 * _pulseCtrl.value);
                if (hintOpacity <= 0) return const SizedBox.shrink();
                return Positioned(
                  left: 0,
                  right: 0,
                  bottom: 64,
                  child: IgnorePointer(
                    child: Opacity(opacity: hintOpacity, child: const _Hint()),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DoorPanel extends StatelessWidget {
  const _DoorPanel({required this.isLeft});
  final bool isLeft;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4A1028), Color(0xFF350B1C), Color(0xFF24060F)],
          stops: [0.0, 0.55, 1.0],
        ),
        border: Border(
          right: isLeft
              ? BorderSide(
                  color: AppColors.gold.withValues(alpha: .35),
                  width: 1,
                )
              : BorderSide.none,
          left: !isLeft
              ? BorderSide(
                  color: AppColors.gold.withValues(alpha: .35),
                  width: 1,
                )
              : BorderSide.none,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .55),
            blurRadius: 26,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Outer gold frame
          Padding(
            padding: EdgeInsets.fromLTRB(
              isLeft ? 22 : 16,
              58,
              isLeft ? 16 : 22,
              58,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: .35),
                  width: 1.2,
                ),
              ),
            ),
          ),
          // Inner gold frame
          Padding(
            padding: EdgeInsets.fromLTRB(
              isLeft ? 34 : 28,
              74,
              isLeft ? 28 : 34,
              74,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: .18),
                  width: 1,
                ),
              ),
            ),
          ),
          // Handle
          Align(
            alignment: isLeft ? Alignment.centerRight : Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(
                right: isLeft ? 10 : 0,
                left: isLeft ? 0 : 10,
              ),
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.goldLight,
                      AppColors.gold,
                      Color(0xFF8A6B1E),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .6),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Center(
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF3A0D20),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 460,
        height: 680,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: [
              AppColors.goldLight.withValues(alpha: .55),
              AppColors.gold.withValues(alpha: .20),
              Colors.transparent,
            ],
            stops: const [0.0, 0.42, 1.0],
          ),
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint();
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.expand_more,
          color: AppColors.gold.withValues(alpha: .95),
          size: 24,
        ),
        const SizedBox(height: 6),
        Text(
          'TAP TO OPEN',
          style: TextStyle(
            color: AppColors.gold.withValues(alpha: .95),
            fontSize: 11,
            letterSpacing: 4,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
