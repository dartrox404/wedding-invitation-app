import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:wedding_app/app/colors.dart';
import 'package:wedding_app/core/routes/transitions.dart';
import 'package:wedding_app/core/services/audio_service.dart';
import 'package:wedding_app/core/services/haptic_service.dart';
import 'package:wedding_app/widgets/monogram.dart';
import 'package:wedding_app/widgets/particle_burst.dart';

import 'invitation_screen.dart';

const Alignment _kSealAlignment = Alignment(0, -0.24);

class DoorScreen extends StatefulWidget {
  const DoorScreen({super.key});

  @override
  State<DoorScreen> createState() => _DoorScreenState();
}

class _DoorScreenState extends State<DoorScreen> with TickerProviderStateMixin {
  late final AnimationController _doorCtrl;
  late final AnimationController _pulseCtrl;
  late final AnimationController _sealExitCtrl;

  late final Animation<double> _doorCurve;
  late final Animation<double> _sealExitCurve;

  bool _opening = false;
  bool _burst = false;

  @override
  void initState() {
    super.initState();

    _doorCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1150),
    );
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    _sealExitCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );

    _doorCurve = CurvedAnimation(
      parent: _doorCtrl,
      curve: Curves.easeInOutCubic,
    );
    _sealExitCurve = CurvedAnimation(
      parent: _sealExitCtrl,
      curve: Curves.easeInCubic,
    );
  }

  Future<void> _open() async {
    if (_opening) return;
    setState(() {
      _opening = true;
      _burst = true;
    });

    // 2.3 heavy haptic + 2.2 creak
    HapticService.instance.doorTap();
    AudioService.instance.playDoorCreak();

    // Start doors + quick seal fade/scale out (240ms)
    _doorCtrl.forward();
    _sealExitCtrl.forward();

    // Wait just 420ms so doors visibly swing open, then transition
    await Future.delayed(const Duration(milliseconds: 420));
    if (!mounted) return;

    HapticService.instance.doorOpened();
    AudioService.instance.playDoorChime();

    Navigator.of(context)
        .pushReplacement(CinematicPageRoute(page: const InvitationScreen()));
  }

  @override
  void dispose() {
    _doorCtrl.dispose();
    _pulseCtrl.dispose();
    _sealExitCtrl.dispose();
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
            // Backdrop
            const _Backdrop(),

            // Golden backlight
            AnimatedBuilder(
              animation: Listenable.merge([_doorCurve, _pulseCtrl]),
              builder: (_, __) {
                final open = _doorCurve.value;
                final pulse =
                    0.5 + 0.5 * math.sin(_pulseCtrl.value * math.pi * 2);
                final glow = (open * 1.1 + pulse * 0.14).clamp(0.0, 1.0);
                return IgnorePointer(
                  child: Opacity(
                    opacity: glow,
                    child: Transform.scale(
                      scale: 0.9 + open * 0.35 + pulse * 0.03,
                      child: const _DoorBacklight(),
                    ),
                  ),
                );
              },
            ),

            // 3D double doors
            AnimatedBuilder(
              animation: _doorCurve,
              builder: (_, __) {
                final t = _doorCurve.value;
                final angle = t * (math.pi / 2) * 0.96;
                final shade = (t * 0.32).clamp(0.0, 0.32);

                return Row(
                  children: [
                    Expanded(
                      child: Transform(
                        alignment: Alignment.centerLeft,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.0014)
                          ..rotateY(-angle),
                        child: _DoorPanel(isLeft: true, shade: shade),
                      ),
                    ),
                    Expanded(
                      child: Transform(
                        alignment: Alignment.centerRight,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.0014)
                          ..rotateY(angle),
                        child: _DoorPanel(isLeft: false, shade: shade),
                      ),
                    ),
                  ],
                );
              },
            ),

            // Bottom dark scrim
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 170,
              child: IgnorePointer(child: _BottomScrim()),
            ),

            // Central seal — exits quickly in 240ms
            Align(
              alignment: _kSealAlignment,
              child: AnimatedBuilder(
                animation: Listenable.merge([_doorCurve, _sealExitCurve]),
                builder: (_, child) {
                  final exit = _sealExitCurve.value;
                  final open = _doorCurve.value;
                  final opacity = (1 - exit).clamp(0.0, 1.0);
                  final scale = (1.0 + open * 0.06) * (1.0 - exit * 0.22);

                  return Opacity(
                    opacity: opacity,
                    child: Transform.scale(scale: scale, child: child),
                  );
                },
                child: const Hero(
                  tag: 'hero-monogram',
                  flightShuttleBuilder: monogramFlightShuttle,
                  child: Monogram(diameter: 96),
                ),
              ),
            ),

            // Particle burst from seal
            if (_burst)
              const ParticleBurst(
                originAlignment: _kSealAlignment,
                particleCount: 48,
              ),

            // Bottom hint
            AnimatedBuilder(
              animation: Listenable.merge([_doorCurve, _pulseCtrl]),
              builder: (_, __) {
                final t = _doorCurve.value;
                final opacity =
                    ((1 - t * 4).clamp(0.0, 1.0)) *
                    (0.65 + 0.35 * _pulseCtrl.value);
                if (opacity <= 0) return const SizedBox.shrink();
                return Positioned(
                  left: 0,
                  right: 0,
                  bottom: 46,
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: opacity.clamp(0.0, 1.0),
                      child: _TapHint(pulse: _pulseCtrl.value),
                    ),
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

// ============================================================================
//  Backdrop
// ============================================================================
class _Backdrop extends StatelessWidget {
  const _Backdrop();
  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF16030B), Color(0xFF0E0207)],
        ),
      ),
    );
  }
}

class _DoorBacklight extends StatelessWidget {
  const _DoorBacklight();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 520,
        height: 760,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: [
              const Color(0xFFFFF2C4).withValues(alpha: .68),
              AppColors.gold.withValues(alpha: .32),
              AppColors.wineLight.withValues(alpha: .12),
              Colors.transparent,
            ],
            stops: const [0.0, 0.35, 0.68, 1.0],
          ),
        ),
      ),
    );
  }
}

class _BottomScrim extends StatelessWidget {
  const _BottomScrim();
  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Color(0xD90E0207), Color(0xFF0E0207)],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
    );
  }
}

// ============================================================================
//  Door panel — sleek seam, cathedral arches, cohesive handle
// ============================================================================
class _DoorPanel extends StatelessWidget {
  const _DoorPanel({required this.isLeft, required this.shade});

  final bool isLeft;
  final double shade;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF430D23), Color(0xFF310819), Color(0xFF210510)],
          stops: [0.0, 0.52, 1.0],
        ),
        // Thin crisp gold seam line (no thick yellow bar)
        border: Border(
          right: isLeft
              ? BorderSide(
                  color: AppColors.gold.withValues(alpha: .45),
                  width: 1.2,
                )
              : BorderSide.none,
          left: !isLeft
              ? BorderSide(
                  color: AppColors.gold.withValues(alpha: .45),
                  width: 1.2,
                )
              : BorderSide.none,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Subtle satin sheen
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: isLeft ? Alignment.centerLeft : Alignment.centerRight,
                end: isLeft ? Alignment.centerRight : Alignment.centerLeft,
                colors: [
                  Colors.black.withValues(alpha: .20),
                  Colors.transparent,
                  AppColors.gold.withValues(alpha: .05),
                ],
                stops: const [0.0, 0.55, 1.0],
              ),
            ),
          ),

          // Slim dark seam shadow (12px, dark — not gold)
          Align(
            alignment: isLeft ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 12,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: isLeft ? Alignment.centerLeft : Alignment.centerRight,
                  end: isLeft ? Alignment.centerRight : Alignment.centerLeft,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: .38),
                  ],
                ),
              ),
            ),
          ),

          // Outer cathedral arch molding
          Padding(
            padding: EdgeInsets.fromLTRB(
              isLeft ? 15 : 11,
              42,
              isLeft ? 11 : 15,
              108,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(78),
                  bottom: Radius.circular(16),
                ),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: .36),
                  width: 1.25,
                ),
              ),
            ),
          ),

          // Inner cathedral arch molding
          Padding(
            padding: EdgeInsets.fromLTRB(
              isLeft ? 25 : 21,
              52,
              isLeft ? 21 : 25,
              118,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(68),
                  bottom: Radius.circular(10),
                ),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: .17),
                  width: 1,
                ),
              ),
            ),
          ),

          // Top keystone ornament
          Align(
            alignment: const Alignment(0, -0.82),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Transform.rotate(
                  angle: math.pi / 4,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: AppColors.gold.withValues(alpha: .55),
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 1,
                  height: 18,
                  color: AppColors.gold.withValues(alpha: .28),
                ),
              ],
            ),
          ),

          // Cohesive sculpted handle
          Align(
            alignment: Alignment(isLeft ? 0.76 : -0.76, 0.24),
            child: const _DoorHandle(),
          ),

          // Rotation shade
          if (shade > 0)
            IgnorePointer(
              child: ColoredBox(color: Colors.black.withValues(alpha: shade)),
            ),
        ],
      ),
    );
  }
}

class _DoorHandle extends StatelessWidget {
  const _DoorHandle();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 34,
      height: 84,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Vertical escutcheon plate
          Align(
            alignment: Alignment.topCenter,
            child: Container(
              width: 13,
              height: 56,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(7),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.goldLight,
                    AppColors.gold,
                    AppColors.goldDeep,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .55),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
            ),
          ),
          // Integrated ring knob overlapping bottom of plate
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(
                  colors: [
                    AppColors.goldLight,
                    AppColors.gold,
                    Color(0xFF7C5E18),
                  ],
                  stops: [0.0, 0.6, 1.0],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .6),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                  BoxShadow(
                    color: AppColors.gold.withValues(alpha: .32),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Center(
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF2E0818),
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

// ============================================================================
//  Bottom hint
// ============================================================================
class _TapHint extends StatelessWidget {
  const _TapHint({required this.pulse});
  final double pulse;

  @override
  Widget build(BuildContext context) {
    final bounce = math.sin(pulse * math.pi) * 3.2;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Transform.translate(
          offset: Offset(0, -bounce),
          child: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.gold,
            size: 26,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: Colors.black.withValues(alpha: .38),
            border: Border.all(color: AppColors.gold.withValues(alpha: .32)),
          ),
          child: const Text(
            'TAP TO OPEN',
            style: TextStyle(
              color: AppColors.goldLight,
              fontSize: 10.5,
              letterSpacing: 4.2,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
