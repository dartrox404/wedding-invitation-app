import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:wedding_app/core/services/haptic_service.dart';

/// Tap-to-flip 3D photo card.
class FlipCard extends StatefulWidget {
  const FlipCard({
    super.key,
    required this.front,
    required this.back,
    this.width = 150,
    this.height = 210,
    this.borderRadius = 22,
  });

  final Widget front;
  final Widget back;
  final double width;
  final double height;
  final double borderRadius;

  @override
  State<FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<FlipCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _toggle() {
    HapticService.instance.selection();
    _ctrl.value < 0.5 ? _ctrl.forward() : _ctrl.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggle,
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, __) {
            final angle = _ctrl.value * math.pi;
            final isBack = angle > math.pi / 2;
            final matrix = Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateY(angle);
            return Transform(
              alignment: Alignment.center,
              transform: matrix,
              child: isBack
                  ? Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()..rotateY(math.pi),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(
                          widget.borderRadius,
                        ),
                        child: widget.back,
                      ),
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(widget.borderRadius),
                      child: widget.front,
                    ),
            );
          },
        ),
      ),
    );
  }
}
