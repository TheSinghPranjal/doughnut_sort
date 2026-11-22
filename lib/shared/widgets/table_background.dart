import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Peach tabletop with a soft diamond (argyle) pattern, like the reference art.
class TableBackground extends StatelessWidget {
  const TableBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: AppColors.background),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const RepaintBoundary(child: CustomPaint(painter: _TablePainter())),
          child,
        ],
      ),
    );
  }
}

class _TablePainter extends CustomPainter {
  const _TablePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0, -0.1),
          radius: 1.0,
          colors: [
            AppColors.backgroundCenter,
            AppColors.background,
            AppColors.backgroundEdge,
          ],
          stops: [0.0, 0.6, 1.0],
        ).createShader(rect),
    );

    // Diamond lattice: every other diamond is slightly lighter.
    final cell = (size.shortestSide / 4.2).clamp(60.0, 140.0);
    final paint = Paint()
      ..color = AppColors.tableDiamond.withValues(alpha: 0.55)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, cell * 0.04);
    final cols = (size.width / cell).ceil() + 2;
    final rows = (size.height / cell).ceil() + 2;
    for (var r = -1; r < rows; r++) {
      for (var c = -1; c < cols; c++) {
        if ((r + c).isOdd) continue;
        final cx = c * cell + (r.isOdd ? cell / 2 : 0);
        final cy = r * cell * 0.5;
        canvas.drawPath(
          Path()
            ..moveTo(cx, cy - cell * 0.5)
            ..lineTo(cx + cell * 0.5, cy)
            ..lineTo(cx, cy + cell * 0.5)
            ..lineTo(cx - cell * 0.5, cy)
            ..close(),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_TablePainter oldDelegate) => false;
}
