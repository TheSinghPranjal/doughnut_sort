import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

/// Geometry of a doughnut stand inside its [Size]: a white round base at the
/// bottom and a grey peg rising from the middle of it.
class _StandGeometry {
  _StandGeometry(this.size);
  final Size size;

  double get w => size.width;
  double get h => size.height;
  double get baseH => w * 0.30; // ellipse height of the base top
  double get thick => w * 0.085;
  Rect get baseTop =>
      Rect.fromLTWH(0, h - baseH - thick, w, baseH); // top surface ellipse
  Rect get baseBottom => baseTop.shift(Offset(0, thick));
  double get pegW => w * 0.17;
  double get pegBottom => baseTop.center.dy;
  RRect pegRect(double bottom) => RRect.fromRectAndRadius(
    Rect.fromLTRB(w / 2 - pegW / 2, 0, w / 2 + pegW / 2, bottom),
    Radius.circular(pegW / 2),
  );
  Path get baseSilhouette => Path()
    ..addOval(baseTop)
    ..addOval(baseBottom)
    ..addRect(Rect.fromLTRB(0, baseTop.center.dy, w, baseBottom.center.dy));
}

void _paintPeg(Canvas canvas, _StandGeometry g, double bottom) {
  final rrect = g.pegRect(bottom);
  canvas.drawRRect(
    rrect,
    Paint()
      ..shader = const LinearGradient(
        colors: [
          AppColors.pegDark,
          AppColors.pegLight,
          Colors.white,
          AppColors.pegLight,
          AppColors.pegDark,
        ],
        stops: [0.0, 0.3, 0.45, 0.7, 1.0],
      ).createShader(rrect.outerRect),
  );
}

/// Back layer of the stand (drawn behind the doughnuts): shadow, base, peg.
class DoughnutStandBackPainter extends CustomPainter {
  DoughnutStandBackPainter({this.selected = false, this.glowColor});

  final bool selected;

  /// When set, the stand glows in this color (completed stand).
  final Color? glowColor;

  @override
  void paint(Canvas canvas, Size size) {
    final g = _StandGeometry(size);
    final sil = g.baseSilhouette;

    if (glowColor != null || selected) {
      canvas.drawPath(
        sil,
        Paint()
          ..color = (glowColor ?? AppColors.tubeSelected).withValues(alpha: 0.9)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, g.w * 0.16),
      );
    }

    // Ground shadow.
    canvas.drawPath(
      sil.shift(Offset(g.w * 0.03, g.w * 0.05)),
      Paint()
        ..color = const Color(0x40401A10)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, g.w * 0.05),
    );

    // Base: side (shaded) then lit top surface.
    canvas.save();
    canvas.clipPath(sil);
    final b = sil.getBounds();
    canvas.drawRect(
      b,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.standBase, AppColors.standBaseShadow],
        ).createShader(b),
    );
    canvas.restore();
    canvas.drawOval(
      g.baseTop,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.4),
          colors: [Colors.white, AppColors.standBase],
        ).createShader(g.baseTop),
    );
    canvas.drawOval(
      g.baseTop,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = g.w * 0.012
        ..color = AppColors.standBaseShadow.withValues(alpha: 0.7),
    );

    _paintPeg(canvas, g, g.pegBottom);
  }

  @override
  bool shouldRepaint(DoughnutStandBackPainter old) =>
      old.selected != selected || old.glowColor != glowColor;
}

/// Front layer, drawn over the doughnuts: the part of the peg that pokes out
/// of the top doughnut's hole.
class DoughnutStandFrontPainter extends CustomPainter {
  DoughnutStandFrontPainter({this.pegCutY});

  /// Peg is redrawn from the top down to this y (the stack top's hole);
  /// null when the stand is empty.
  final double? pegCutY;

  @override
  void paint(Canvas canvas, Size size) {
    final cut = pegCutY;
    if (cut == null) return;
    final g = _StandGeometry(size);
    _paintPeg(canvas, g, cut.clamp(0.0, g.pegBottom));
  }

  @override
  bool shouldRepaint(DoughnutStandFrontPainter old) => old.pegCutY != pegCutY;
}

/// Standalone doughnut stand (used on the home screen and in tests). The game
/// board composes the painters around the doughnuts for correct layering.
class DoughnutStandWidget extends StatelessWidget {
  const DoughnutStandWidget({
    super.key,
    required this.width,
    required this.height,
    this.selected = false,
    this.glowColor,
    this.child,
  });

  final double width;
  final double height;
  final bool selected;
  final Color? glowColor;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: DoughnutStandBackPainter(
          selected: selected,
          glowColor: glowColor,
        ),
        child: child,
      ),
    );
  }
}
