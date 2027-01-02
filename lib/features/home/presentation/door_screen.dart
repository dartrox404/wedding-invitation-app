import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:wedding_app/app/colors.dart';
import 'package:wedding_app/core/routes/transitions.dart';
import 'package:wedding_app/core/services/audio_service.dart';
import 'package:wedding_app/core/services/haptic_service.dart';
import 'package:wedding_app/widgets/monogram.dart';
import 'package:wedding_app/widgets/particle_burst.dart';

import 'invitation_screen.dart';

/// Vertical alignment of the central seal (upper-middle seam).
const Alignment _kSealAlignment = Alignment(0, -0.26);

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
      duration: const Duration(milliseconds: 1750),
    );
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _doorCurve = CurvedAnimation(
      parent: _doorCtrl,
      curve: Curves.easeInOutCubic,
    );
  }

  Future<void> _open() async {
    if (_opening) return;

    // 2.3 — heavy haptic + 2.2 — creak SFX
    HapticService.instance.doorTap();
    AudioService.instance.playDoorCreak();

    setState(() {
      _opening = true;
      _burst = true;
    });

    await _doorCtrl.forward();
    if (!mounted) return;

    // 2.3 — soft haptic on open complete + 2.2 — golden chime
    HapticService.instance.doorOpened();
    AudioService.instance.playDoorChime();

    await Future.delayed(const Duration(milliseconds: 90));
    if (!mounted) return;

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
            // 1. Ambient dark backdrop
            const _Backdrop(),

            // 2. Warm golden light spilling from behind the doors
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

            // 3. Full-bleed 3D double doors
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

            // 4. Bottom dark scrim so hint is always crisp & seam never cuts it
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 170,
              child: IgnorePointer(child: _BottomScrim()),
            ),

            // 5. Central wax-seal monogram (Hero source) — sits above handles
            Align(
              alignment: _kSealAlignment,
              child: AnimatedBuilder(
                animation: _doorCurve,
                builder: (_, child) {
                  final t = _doorCurve.value;
                  return Transform.scale(scale: 1.0 + t * 0.08, child: child);
                },
                child: const Hero(
                  tag: 'hero-monogram',
                  flightShuttleBuilder: monogramFlightShuttle,
                  child: Monogram(diameter: 104),
                ),
              ),
            ),

            // 6. Golden particle burst from the seal
            if (_burst)
              const ParticleBurst(
                originAlignment: _kSealAlignment,
                particleCount: 48,
              ),

            // 7. Bottom hint — completely clear of doors and seam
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

// ============================================================================
//  Golden backlight behind doors
// ============================================================================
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
              const Color(0xFFFFF2C4).withValues(alpha: .70),
              AppColors.gold.withValues(alpha: .35),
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

// ============================================================================
//  Bottom scrim
// ============================================================================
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
//  Door panel — full-bleed, cathedral-arched double molding, sculpted handle
// ============================================================================
class _DoorPanel extends StatelessWidget {
  const _DoorPanel({required this.isLeft, required this.shade});

  final bool isLeft;
  final double shade;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [
            Color(0xFF430D23),
            Color(0xFF310819),
            Color(0xFF210510),
          ],
          stops: [0.0, 0.52, 1.0],
        ),
        border: Border(
          right: isLeft
              ? BorderSide(
                  color: AppColors.gold.withValues(alpha: .55),
                  width: 1.5,
                )
              : BorderSide.none,
          left: !isLeft
              ? BorderSide(
                  color: AppColors.gold.withValues(alpha: .55),
                  width: 1.5,
                )
              : BorderSide.none,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Subtle vertical satin sheen
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: isLeft ? Alignment.centerLeft : Alignment.centerRight,
                end: isLeft ? Alignment.centerRight : Alignment.centerLeft,
                colors: [
                  Colors.black.withValues(alpha: .22),
                  Colors.transparent,
                  AppColors.gold.withValues(alpha: .06),
                ],
                stops: const [0.0, 0.55, 1.0],
              ),
            ),
          ),

          // Inner seam bevel shadow
          Align(
            alignment: isLeft ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 22,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: isLeft ? Alignment.centerLeft : Alignment.centerRight,
                  end: isLeft ? Alignment.centerRight : Alignment.centerLeft,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: .35),
                    AppColors.gold.withValues(alpha: .14),
                  ],
                  stops: const [0.0, 0.65, 1.0],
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
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: .18),
                    Colors.transparent,
                    Colors.black.withValues(alpha: .12),
                  ],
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

          // Top arch keystone ornament (diamond + flanking dots)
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

          // Sculpted vertical handle — sits cleanly BELOW the central seal
          Align(
            alignment: Alignment(
              isLeft ? 0.80 : -0.80,
              0.24, // ~62% down screen; seal is at -0.26 (~37%)
            ),
            child: _DoorHandle(isLeft: isLeft),
          ),

          // 3D rotation shade overlay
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
  const _DoorHandle({required this.isLeft});
  final bool isLeft;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Escutcheon plate
        Container(
          width: 14,
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.goldLight, AppColors.gold, AppColors.goldDeep],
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
        const SizedBox(height: 6),
        // Ring/knob
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(
              colors: [AppColors.goldLight, AppColors.gold, Color(0xFF7C5E18)],
              stops: [0.0, 0.6, 1.0],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .6),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: AppColors.gold.withValues(alpha: .35),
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
      ],
    );
  }
}

// ============================================================================
//  Bottom tap hint
// ============================================================================
class _TapHint extends StatelessWidget {
  const _TapHint({required this.pulse});
  final double pulse;

  @override
  Widget build(BuildContext context) {
    final bounce = math.sin(pulse * math.pi) * 3.5;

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
            color: Colors.black.withValues(alpha: .35),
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
