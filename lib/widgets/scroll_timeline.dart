import 'package:material_ui/material_ui.dart';
import 'package:wedding_app/app/colors.dart';

/// Vertical golden line that draws itself as the user scrolls.
/// Nodes "light up" once progress passes them.
class ScrollTimeline extends StatelessWidget {
  const ScrollTimeline({
    super.key,
    required this.scrollController,
    this.nodes = const [0.14, 0.38, 0.62, 0.86],
  });

  final ScrollController scrollController;
  final List<double> nodes;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: scrollController,
      builder: (_, __) {
        final hasClients =
            scrollController.hasClients &&
            scrollController.position.hasContentDimensions;
        final max = hasClients ? scrollController.position.maxScrollExtent : 1;
        final progress = hasClients && max > 0
            ? (scrollController.offset / max).clamp(0.0, 1.0)
            : 0.0;
        return CustomPaint(
          painter: _TimelinePainter(progress: progress, nodes: nodes),
          size: Size.infinite,
        );
      },
    );
  }
}

class _TimelinePainter extends CustomPainter {
  _TimelinePainter({required this.progress, required this.nodes});
  final double progress;
  final List<double> nodes;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;

    // Faint track
    canvas.drawLine(
      Offset(cx, 0),
      Offset(cx, size.height),
      Paint()
        ..color = AppColors.gold.withValues(alpha: .16)
        ..strokeWidth = 2,
    );

    // Drawn progress line
    canvas.drawLine(
      Offset(cx, 0),
      Offset(cx, size.height * progress),
      Paint()
        ..color = AppColors.gold
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );

    // Nodes
    for (final n in nodes) {
      final y = n * size.height;
      final reached = n <= progress;

      if (reached) {
        canvas.drawCircle(
          Offset(cx, y),
          9,
          Paint()
            ..color = AppColors.gold.withOpacity(0.35)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
        );
      }
      canvas.drawCircle(
        Offset(cx, y),
        4.5,
        Paint()
          ..color = reached ? AppColors.gold : AppColors.gold.withOpacity(0.35),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TimelinePainter old) =>
      old.progress != progress;
}
