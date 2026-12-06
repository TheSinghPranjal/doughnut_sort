import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import 'doughnut_widget.dart';

/// Geometry of a doughnut stand inside its [Size]: a white round base at the
/// bottom and a cylindrical rod rising from the middle of it.
class _StandGeometry {
  _StandGeometry(this.size);
  final Size size;

  double get w => size.width;
  double get h => size.height;
  double get baseH => w * 0.30; // ellipse height of the base top
  double get thick => w * 0.10;
  Rect get baseTop =>
      Rect.fromLTWH(0, h - baseH - thick, w, baseH); // top surface ellipse
  Rect get baseBottom => baseTop.shift(Offset(0, thick));
  double get pegW => w * 0.19;

  /// The rod's ends are ellipses in the same perspective as the base.
  double get capH => pegW * baseH / w;
  double get pegBottom => baseTop.center.dy;
  Path get baseSilhouette => Path()
    ..addOval(baseTop)
    ..addOval(baseBottom)
    ..addRect(Rect.fromLTRB(0, baseTop.center.dy, w, baseBottom.center.dy));
}

const _pegShade = LinearGradient(
  colors: [
    Color(0xFFC9BFC4),
    Color(0xFFF3EEF0),
    Colors.white,
    Color(0xFFF6F1F3),
    Color(0xFFDCD2D7),
    Color(0xFFAFA3A9),
  ],
  stops: [0.0, 0.22, 0.36, 0.55, 0.82, 1.0],
);

/// The rod as a lit cylinder: shaded body with a rounded, elliptical top
/// cap. [bottom] is where the drawn body ends (square end; whatever covers
/// it hides the cut).
void _paintPeg(Canvas canvas, _StandGeometry g, double bottom) {
  final left = g.w / 2 - g.pegW / 2;
  final capY = g.pegW * 0.35; // center of the top cap ellipse
  if (bottom <= capY) return;
  final body = Rect.fromLTRB(left, capY, left + g.pegW, bottom);
  canvas.drawRect(body, Paint()..shader = _pegShade.createShader(body));

  // Domed top: half-ellipse dome above the cap ellipse.
  final dome = Rect.fromLTRB(left, 0, left + g.pegW, capY * 2);
  canvas.drawArc(
    dome,
    math.pi,
    math.pi,
    true,
    Paint()..shader = _pegShade.createShader(dome),
  );
  final cap = Rect.fromCenter(
    center: Offset(g.w / 2, capY),
    width: g.pegW,
    height: g.capH,
  );
  canvas.drawOval(
    cap.shift(Offset(0, -capY * 0.35)),
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.4, -0.4),
        colors: [Colors.white, Color(0xFFE2E2E8)],
      ).createShader(cap),
  );
  // Specular streak down the lit side.
  final streak = Rect.fromLTWH(
    left + g.pegW * 0.28,
    capY * 0.6,
    g.pegW * 0.12,
    bottom - capY * 0.6,
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(streak, Radius.circular(g.pegW * 0.06)),
    Paint()..color = Colors.white.withValues(alpha: 0.8),
  );
  // Thin outline so the rod reads against pale icing.
  final outline = Path()
    ..moveTo(left, bottom)
    ..lineTo(left, capY)
    ..arcTo(dome, math.pi, math.pi, false)
    ..lineTo(left + g.pegW, bottom);
  canvas.drawPath(
    outline,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = g.w * 0.008
      ..color = const Color(0x33000000),
  );
}

/// Back layer of the stand (drawn behind the doughnuts): shadow, base, rod.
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
    canvas.drawOval(
      g.baseBottom.inflate(g.w * 0.03).shift(Offset(g.w * 0.02, g.w * 0.04)),
      Paint()
        ..color = const Color(0x55401A10)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, g.w * 0.05),
    );

    // Base side: rounded shading left to right, darker towards the bottom.
    canvas.save();
    canvas.clipPath(sil);
    final b = sil.getBounds();
    canvas.drawRect(
      b,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0xFFBDB4AE),
            Color(0xFFF7F4F1),
            Color(0xFFE9E3DE),
            Color(0xFFA89E97),
          ],
          stops: [0.0, 0.3, 0.65, 1.0],
        ).createShader(b),
    );
    canvas.drawRect(
      b,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00000000), Color(0x30000000)],
        ).createShader(b),
    );
    canvas.restore();

    // Top surface, lit from the upper left, with a bevel highlight.
    canvas.drawOval(
      g.baseTop,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.5),
          radius: 0.9,
          colors: [Colors.white, AppColors.standBase, Color(0xFFDCD5CF)],
          stops: [0.0, 0.6, 1.0],
        ).createShader(g.baseTop),
    );
    canvas.drawOval(
      g.baseTop.deflate(g.w * 0.012),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = g.w * 0.014
        ..color = Colors.white.withValues(alpha: 0.9),
    );
    canvas.drawOval(
      g.baseTop,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = g.w * 0.008
        ..color = AppColors.standBaseShadow,
    );

    // Contact shadow where the rod meets the base.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(g.w / 2, g.pegBottom + g.capH * 0.2),
        width: g.pegW * 2.0,
        height: g.capH * 1.6,
      ),
      Paint()
        ..color = const Color(0x40000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, g.w * 0.025),
    );
    _paintPeg(canvas, g, g.pegBottom);
  }

  @override
  bool shouldRepaint(DoughnutStandBackPainter old) =>
      old.selected != selected || old.glowColor != glowColor;
}

/// Front layer, drawn over the doughnuts: the rod coming out of the top
/// doughnut's hole. Above the hole it covers the doughnut's far rim; inside
/// the hole it is clipped by the near lip, so it reads as passing through.
class DoughnutStandFrontPainter extends CustomPainter {
  DoughnutStandFrontPainter({this.pegCutY, this.doughnutSize});

  /// Center y of the top resting doughnut's hole; null when the stand is
  /// empty.
  final double? pegCutY;

  /// Side of the top doughnut's box, to size its hole. When null the rod is
  /// cut straight at [pegCutY].
  final double? doughnutSize;

  @override
  void paint(Canvas canvas, Size size) {
    final cut = pegCutY;
    if (cut == null) return;
    final g = _StandGeometry(size);
    final d = doughnutSize;
    if (d == null) {
      _paintPeg(canvas, g, cut.clamp(0.0, g.pegBottom));
      return;
    }
    final hole = DoughnutGeometry(Size.square(d)).holeRect;
    final holeRect = Rect.fromCenter(
      center: Offset(g.w / 2, cut),
      width: hole.width,
      height: hole.height,
    );
    final visible = Path()
      ..addRect(Rect.fromLTRB(0, -g.h, g.w, cut))
      ..addOval(holeRect);
    canvas.save();
    canvas.clipPath(visible);
    _paintPeg(canvas, g, holeRect.bottom);
    // The rod darkens as it sinks into the hole (only on the rod itself).
    canvas.clipRect(
      Rect.fromLTRB(
        g.w / 2 - g.pegW / 2,
        holeRect.center.dy - holeRect.height * 0.1,
        g.w / 2 + g.pegW / 2,
        holeRect.bottom,
      ),
    );
    canvas.drawRect(
      Rect.fromLTRB(0, holeRect.top, g.w, holeRect.bottom),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00000000), Color(0x22000000), Color(0x99000000)],
          stops: [0.0, 0.45, 1.0],
        ).createShader(holeRect),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(DoughnutStandFrontPainter old) =>
      old.pegCutY != pegCutY || old.doughnutSize != doughnutSize;
}

/// Standalone doughnut stand (used on the home screen and in tests). The rod
/// passes through the hole of the top doughnut when [pegCutY] and
/// [doughnutSize] are given. The game board composes the painters itself.
class DoughnutStandWidget extends StatelessWidget {
  const DoughnutStandWidget({
    super.key,
    required this.width,
    required this.height,
    this.selected = false,
    this.glowColor,
    this.pegCutY,
    this.doughnutSize,
    this.child,
  });

  final double width;
  final double height;
  final bool selected;
  final Color? glowColor;
  final double? pegCutY;
  final double? doughnutSize;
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
        foregroundPainter: pegCutY == null
            ? null
            : DoughnutStandFrontPainter(
                pegCutY: pegCutY,
                doughnutSize: doughnutSize,
              ),
        child: child,
      ),
    );
  }
}
