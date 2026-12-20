import 'package:flutter/widgets.dart';

import '../theme/tokens/app_dimens.dart';

/// A dashed rounded border around [child] (free seats, the lobby's hint bar).
class DashedBorder extends StatelessWidget {
  const DashedBorder({
    super.key,
    required this.color,
    required this.radius,
    required this.child,
    this.width = AppDimens.borderMedium,
  });

  final Color color;
  final double radius;
  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: _DashedPainter(color: color, radius: radius, width: width, dash: AppDimens.space4),
      child: child,
    );
  }
}

class _DashedPainter extends CustomPainter {
  const _DashedPainter({required this.color, required this.radius, required this.width, required this.dash});

  final Color color;
  final double radius;
  final double width;
  final double dash;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius((Offset.zero & size).deflate(width / 2), Radius.circular(radius)));
    for (final metric in path.computeMetrics()) {
      // Whole dashes only, so the last one never runs into the first.
      final count = (metric.length / (dash * 2)).round();
      if (count == 0) continue;
      final step = metric.length / count;
      for (var i = 0; i < count; i++) {
        canvas.drawPath(metric.extractPath(i * step, i * step + step / 2), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedPainter old) =>
      old.color != color || old.radius != radius || old.width != width || old.dash != dash;
}
