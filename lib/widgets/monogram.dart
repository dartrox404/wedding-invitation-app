import 'package:material_ui/material_ui.dart';
import 'package:wedding_app/app/colors.dart';

/// Refined circular monogram seal.
/// Uses [diameter] directly so layout is predictable at any size.
class Monogram extends StatelessWidget {
  const Monogram({super.key, this.diameter = 96, this.showGlow = true});

  final double diameter;
  final bool showGlow;

  @override
  Widget build(BuildContext context) {
    final ringWidth = (diameter * 0.022).clamp(1.0, 2.2);

    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            const Color(0xFF4A1028),
            const Color(0xFF2A0715),
            const Color(0xFF1A0511),
          ],
          stops: const [0.0, 0.65, 1.0],
        ),
        border: Border.all(color: AppColors.gold, width: ringWidth),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: AppColors.gold.withValues(alpha: .42),
                  blurRadius: diameter * 0.30,
                  spreadRadius: diameter * 0.02,
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: .55),
                  blurRadius: diameter * 0.16,
                  offset: Offset(0, diameter * 0.06),
                ),
              ]
            : null,
      ),
      child: Padding(
        padding: EdgeInsets.all(diameter * 0.085),
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.gold.withValues(alpha: .42),
              width: (ringWidth * 0.65).clamp(0.6, 1.2),
            ),
          ),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: diameter * 0.11),
              child: Text(
                'A  &  M',
                maxLines: 1,
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontFamilyFallback: const ['Times New Roman', 'serif'],
                  fontSize: diameter * 0.28,
                  fontWeight: FontWeight.w400,
                  letterSpacing: diameter * 0.025,
                  color: AppColors.goldLight,
                  height: 1.1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shared Hero shuttle that smoothly interpolates seal diameter.
Widget monogramFlightShuttle(
  BuildContext context,
  Animation<double> animation,
  HeroFlightDirection direction,
  BuildContext fromHeroContext,
  BuildContext toHeroContext,
) {
  const doorDiameter = 104.0;
  const headerDiameter = 44.0;

  return AnimatedBuilder(
    animation: animation,
    builder: (context, _) {
      final t = Curves.easeInOutCubic.transform(animation.value);
      final isPush = direction == HeroFlightDirection.push;
      final from = isPush ? doorDiameter : headerDiameter;
      final to = isPush ? headerDiameter : doorDiameter;
      final d = from + (to - from) * t;
      return Material(
        color: Colors.transparent,
        child: Monogram(diameter: d, showGlow: true),
      );
    },
  );
}
