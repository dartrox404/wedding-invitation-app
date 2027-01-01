import 'package:material_ui/material_ui.dart';
import 'package:wedding_app/app/colors.dart';

/// Shimmering gold gradient sweep across text.
class AnimatedGoldName extends StatefulWidget {
  const AnimatedGoldName(
    this.text, {
    super.key,
    this.fontSize = 46,
    this.letterSpacing = 3,
  });

  final String text;
  final double fontSize;
  final double letterSpacing;

  @override
  State<AnimatedGoldName> createState() => _AnimatedGoldNameState();
}

class _AnimatedGoldNameState extends State<AnimatedGoldName>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        final t = _ctrl.value;
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment(-1 + t * 2.5, -1),
              end: Alignment(1 + t * 2.5, 1),
              colors: const [
                AppColors.goldDeep,
                AppColors.gold,
                AppColors.goldLight,
                Colors.white,
                AppColors.goldLight,
                AppColors.gold,
                AppColors.goldDeep,
              ],
              stops: const [0.0, 0.2, 0.35, 0.5, 0.65, 0.8, 1.0],
            ).createShader(bounds);
          },
          child: Text(
            widget.text,
            style: TextStyle(
              fontFamily: 'Georgia',
              fontFamilyFallback: const ['Times New Roman', 'serif'],
              fontSize: widget.fontSize,
              fontWeight: FontWeight.w400,
              letterSpacing: widget.letterSpacing,
              color: Colors.white,
              height: 1.15,
            ),
          ),
        );
      },
    );
  }
}
