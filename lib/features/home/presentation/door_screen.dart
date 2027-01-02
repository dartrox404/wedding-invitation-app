import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:wedding_app/app/colors.dart';
import 'package:wedding_app/core/services/audio_service.dart';
import 'package:wedding_app/core/services/haptic_service.dart';
import 'package:wedding_app/widgets/monogram.dart';
import 'package:wedding_app/widgets/particle_burst.dart';

import 'invitation_screen.dart';

const Alignment _kDoorSealAlignment = Alignment(0, -0.22);
const Alignment _kHeaderSealAlignment = Alignment(0, -0.79);

class DoorScreen extends StatefulWidget {
  const DoorScreen({super.key});

  @override
  State<DoorScreen> createState() => _DoorScreenState();
}

class _DoorScreenState extends State<DoorScreen> with TickerProviderStateMixin {
  late final AnimationController _doorCtrl;
  late final AnimationController _pulseCtrl;
  late final Animation<double> _doorCurve;
  late final Animation<double> _contentFade;
  late final Animation<double> _contentScale;

  bool _opening = false;
  bool _doorsGone = false;
  bool _burst = false;
  bool _chimePlayed = false;

  @override
  void initState() {
    super.initState();

    // Re-apply audio context once the engine is fully attached.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AudioService.instance.ensureAudioContext();
    });

    _doorCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..addListener(_onDoorTick);

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _doorCurve = CurvedAnimation(
      parent: _doorCtrl,
      curve: Curves.easeInOutCubic,
    );

    _contentFade = CurvedAnimation(
      parent: _doorCtrl,
      curve: const Interval(0.04, 0.62, curve: Curves.easeOut),
    );

    _contentScale = Tween<double>(begin: 1.06, end: 1.0).animate(
      CurvedAnimation(
        parent: _doorCtrl,
        curve: const Interval(0.04, 0.92, curve: Curves.easeOutCubic),
      ),
    );
  }

  void _onDoorTick() {
    final t = _doorCtrl.value;

    if (!_chimePlayed && t >= 0.72) {
      _chimePlayed = true;
      HapticService.instance.doorOpened();
      AudioService.instance.playDoorChime();
    }

    if (_doorCtrl.status == AnimationStatus.completed && !_doorsGone) {
      setState(() => _doorsGone = true);
    }
  }

  Future<void> _open() async {
    if (_opening) return;
    setState(() {
      _opening = true;
      _burst = true;
    });

    // 2.3 heavy haptic + 2.2 creak SFX
    HapticService.instance.doorTap();
    AudioService.instance.playDoorCreak();

    _doorCtrl.forward(from: 0);

    // 2.1 Start ambient music shortly after the creak begins.
    // The small delay avoids first-play audio-focus contention on Android.
    Future.delayed(const Duration(milliseconds: 250), () {
      if (mounted) AudioService.instance.setShouldPlayMusic(true);
    });
  }

  @override
  void dispose() {
    _doorCtrl.removeListener(_onDoorTick);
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
            // 1. Invitation content already mounted behind the doors.
            // As doors open, it smoothly fades + scales in (zero lag).
            FadeTransition(
              opacity: _contentFade,
              child: ScaleTransition(
                scale: _contentScale,
                child: InvitationScreen(
                  doorProgress: _doorCtrl,
                  active: _opening,
                  embedded: true,
                ),
              ),
            ),

            // 2. Warm golden backlight spilling through the opening doors
            AnimatedBuilder(
              animation: Listenable.merge([_doorCurve, _pulseCtrl]),
              builder: (_, __) {
                final open = _doorCurve.value;
                final pulse =
                    0.5 + 0.5 * math.sin(_pulseCtrl.value * math.pi * 2);
                final opacity = (open * 0.9 + (open < 0.05 ? pulse * 0.10 : 0))
                    .clamp(0.0, 1.0);
                if (opacity <= 0.01) return const SizedBox.shrink();
                return IgnorePointer(
                  child: Opacity(
                    opacity: opacity * 0.55,
                    child: const _DoorBacklight(),
                  ),
                );
              },
            ),

            // 3. Full-bleed 3D double doors (removed once opening completes)
            if (!_doorsGone)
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

            // 4. Bottom scrim (only while doors are present)
            if (!_doorsGone)
              const Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 170,
                child: IgnorePointer(child: _BottomScrim()),
              ),

            // 5. Monogram seal — flies smoothly to header slot as doors open
            if (!_doorsGone)
              AnimatedBuilder(
                animation: _doorCtrl,
                builder: (_, __) {
                  final flyT = CurvedAnimation(
                    parent: _doorCtrl,
                    curve: const Interval(
                      0.14,
                      0.76,
                      curve: Curves.easeInOutCubic,
                    ),
                  ).value;

                  final align = Alignment.lerp(
                    _kDoorSealAlignment,
                    _kHeaderSealAlignment,
                    flyT,
                  )!;
                  final diameter = 96.0 + (44.0 - 96.0) * flyT;

                  // Fade out flying seal right as header seal settles
                  final opacity = _doorCtrl.value >= 0.76 ? 0.0 : 1.0;

                  return IgnorePointer(
                    child: Align(
                      alignment: align,
                      child: Opacity(
                        opacity: opacity,
                        child: Monogram(diameter: diameter, showGlow: true),
                      ),
                    ),
                  );
                },
              ),

            // 6. Particle burst from center seal
            if (_burst)
              const ParticleBurst(
                originAlignment: _kDoorSealAlignment,
                particleCount: 48,
              ),

            // 7. Bottom tap hint — positioned slightly lower, clear of edges
            if (!_doorsGone)
              AnimatedBuilder(
                animation: Listenable.merge([_doorCurve, _pulseCtrl]),
                builder: (_, __) {
                  final t = _doorCurve.value;
                  final opacity =
                      (1 - t * 7).clamp(0.0, 1.0) *
                      (0.72 + 0.28 * _pulseCtrl.value);
                  if (opacity <= 0.01) return const SizedBox.shrink();
                  return Positioned(
                    left: 0,
                    right: 0,
                    bottom: 30,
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
//  Backlight & Scrim
// ============================================================================
class _DoorBacklight extends StatelessWidget {
  const _DoorBacklight();
  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, -0.15),
          radius: 0.85,
          colors: [
            const Color(0xFFFFF2C4).withValues(alpha: .65),
            AppColors.gold.withValues(alpha: .28),
            Colors.transparent,
          ],
          stops: const [0.0, 0.40, 1.0],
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
          colors: [Colors.transparent, Color(0xC00E0207), Color(0xFF0E0207)],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
    );
  }
}

// ============================================================================
//  Door Panel — handles moved down to 0.44 for professional balance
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
          // Satin sheen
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

          // Slim dark seam shadow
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

          // Sculpted handle — moved down to y = 0.44 (~72% down door)
          Align(
            alignment: Alignment(isLeft ? 0.76 : -0.76, 0.44),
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
//  Tap hint
// ============================================================================
class _TapHint extends StatelessWidget {
  const _TapHint({required this.pulse});
  final double pulse;

  @override
  Widget build(BuildContext context) {
    final bounce = math.sin(pulse * math.pi) * 3.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Transform.translate(
          offset: Offset(0, -bounce),
          child: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.gold,
            size: 24,
          ),
        ),
        const SizedBox(height: 2),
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
