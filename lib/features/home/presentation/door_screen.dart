import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:wedding_app/app/colors.dart';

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
  late final Animation<double> _contentOpacity;
  late final Animation<double> _contentScale;

  final ValueNotifier<bool> _gate = ValueNotifier(false);

  bool _opening = false;
  bool _doorsGone = false;

  @override
  void initState() {
    super.initState();

    _doorCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    );
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _doorCurve = CurvedAnimation(
      parent: _doorCtrl,
      curve: Curves.easeInOutCubic,
    );

    _contentOpacity = CurvedAnimation(
      parent: _doorCtrl,
      curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
    );

    _contentScale = Tween<double>(begin: 1.08, end: 1.0).animate(
      CurvedAnimation(
        parent: _doorCtrl,
        curve: const Interval(0.0, 0.8, curve: Curves.easeOutCubic),
      ),
    );

    _doorCtrl.addListener(_onDoorTick);
  }

  void _onDoorTick() {
    if (!_gate.value && _doorCtrl.value > 0.72) {
      _gate.value = true; // unlocks scroll-reveal animations
    }
  }

  Future<void> _open() async {
    if (_opening) return;
    setState(() => _opening = true);
    await _doorCtrl.forward();
    if (!mounted) return;
    setState(() => _doorsGone = true);
    _pulseCtrl.stop();
  }

  @override
  void dispose() {
    _doorCtrl.removeListener(_onDoorTick);
    _doorCtrl.dispose();
    _pulseCtrl.dispose();
    _gate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.plumDark,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ---- Invitation content (behind the doors) ----
          FadeTransition(
            opacity: _contentOpacity,
            child: ScaleTransition(
              scale: _contentScale,
              child: InvitationScreen(gate: _gate),
            ),
          ),

          // ---- Door layer ----
          if (!_doorsGone)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _open,
              child: _DoorLayer(door: _doorCurve, pulse: _pulseCtrl),
            ),
        ],
      ),
    );
  }
}

// =====================================================================
//  Door Layer
// =====================================================================
class _DoorLayer extends StatelessWidget {
  const _DoorLayer({required this.door, required this.pulse});

  final Animation<double> door;
  final Animation<double> pulse;

  Matrix4 _matrix(double angle) => Matrix4.identity()
    ..setEntry(3, 2, 0.0012)
    ..rotateY(angle);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([door, pulse]),
      builder: (context, _) {
        final t = door.value;
        final angle = t * (math.pi / 2) * 0.97;

        final hintOpacity =
            ((1 - t * 4).clamp(0.0, 1.0)) * (0.55 + 0.45 * pulse.value);
        final glowOpacity =
            math.sin(t * math.pi).clamp(0.0, 1.0).toDouble() * 0.85;

        return Stack(
          fit: StackFit.expand,
          children: [
            // Golden light spilling from behind the doors
            IgnorePointer(
              child: Opacity(opacity: glowOpacity, child: const _Glow()),
            ),

            // The two door panels
            Row(
              children: [
                Expanded(
                  child: Transform(
                    alignment: Alignment.centerLeft,
                    transform: _matrix(-angle),
                    child: const _DoorPanel(isLeft: true),
                  ),
                ),
                Expanded(
                  child: Transform(
                    alignment: Alignment.centerRight,
                    transform: _matrix(angle),
                    child: const _DoorPanel(isLeft: false),
                  ),
                ),
              ],
            ),

            // Hint text
            if (hintOpacity > 0)
              Positioned(
                left: 0,
                right: 0,
                bottom: 64,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: hintOpacity.clamp(0.0, 1.0),
                    child: const _Hint(),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

// =====================================================================
//  Single door panel
// =====================================================================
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

          // Monogram letter (A / M)
          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: 100),
              child: Text(
                isLeft ? 'A' : 'U',
                style: const TextStyle(
                  fontFamily: 'Georgia',
                  fontFamilyFallback: ['Times New Roman', 'serif'],
                  fontSize: 52,
                  fontWeight: FontWeight.w300,
                  color: AppColors.gold,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),

          // Decorative bottom flourish
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 110),
              child: Transform.rotate(
                angle: 0.785398, // 45°
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: .55),
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
              ),
            ),
          ),

          // Door handle near the seam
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

// =====================================================================
//  Golden glow behind the doors
// =====================================================================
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

// =====================================================================
//  "Tap to open" hint
// =====================================================================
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
