import 'package:material_ui/material_ui.dart';
import 'package:wedding_app/app/colors.dart';

/// Circular gold monogram used both on the door (large) and in the
/// invitation header (small), connected by a [Hero] transition.
class Monogram extends StatelessWidget {
  const Monogram({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size * 2.4,
      height: size * 2.4,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.gold.withValues(alpha: .85),
          width: size * 0.05,
        ),
        gradient: RadialGradient(
          colors: [
            AppColors.gold.withValues(alpha: .24),
            AppColors.gold.withValues(alpha: .03),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withValues(alpha: .35),
            blurRadius: size * 0.4,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Text(
        'A & M',
        style: TextStyle(
          fontFamily: 'Georgia',
          fontFamilyFallback: const ['Times New Roman', 'serif'],
          fontSize: size * 0.42,
          fontWeight: FontWeight.w400,
          letterSpacing: size * 0.06,
          color: AppColors.gold,
        ),
      ),
    );
  }
}

/// Shared Hero flight shuttle that smoothly interpolates the monogram size.
Widget monogramFlightShuttle(
  BuildContext context,
  Animation<double> animation,
  HeroFlightDirection direction,
  BuildContext fromHeroContext,
  BuildContext toHeroContext,
) {
  const doorSize = 42.0; // source on the door
  const headerSize = 16.0; // target in the invitation header

  return AnimatedBuilder(
    animation: animation,
    builder: (context, _) {
      final t = Curves.easeInOutCubic.transform(animation.value);
      final isPush = direction == HeroFlightDirection.push;
      final from = isPush ? doorSize : headerSize;
      final to = isPush ? headerSize : doorSize;
      final size = from + (to - from) * t;
      return Material(
        color: Colors.transparent,
        child: Monogram(size: size),
      );
    },
  );
}
