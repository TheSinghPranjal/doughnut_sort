import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

/// Shared doughnut geometry, expressed as fractions of the square box (side
/// `s`) the doughnut is drawn in. The doughnut is a torus seen from above at
/// an angle: a top face ellipse, and a rounded side that bulges out past the
/// top face at mid-height. It is vertically centered in the box.
class DoughnutGeometry {
  DoughnutGeometry(Size size) : s = size.shortestSide, cx = size.width / 2 {
    cy = size.height / 2 - thick / 2;
  }

  final double s;
  final double cx;
  late final double cy;

  /// Widest half-width (middle of the side).
  double get rx => s * 0.49;
  double get ry => s * 0.30;

  /// Half-axes of the top (and bottom) face, smaller than the bulge.
  double get rxTop => s * 0.455;
  double get ryTop => ry * rxTop / rx;
  double get thick => s * 0.18;
  double get holeRx => s * 0.165;
  double get holeRy => s * 0.095;

  /// Hole center, relative to the box center, as a fraction of [s]. Stands
  /// use it to run their peg through the hole.
  static const holeCenterDy = -0.078;

  /// Total drawn height as a fraction of [s] (upper bound).
  static const heightFactor = 0.78;

  Rect get topRect => Rect.fromCenter(
    center: Offset(cx, cy),
    width: rxTop * 2,
    height: ryTop * 2,
  );
  Rect get bottomRect => topRect.shift(Offset(0, thick));
  Rect get holeRect => Rect.fromCenter(
    center: Offset(cx, cy + s * 0.012),
    width: holeRx * 2,
    height: holeRy * 2,
  );

  /// Ellipse of the side at height fraction [u] (0 = top face, 1 = bottom).
  Rect sliceRect(double u) {
    final b = math.sqrt((1 - math.pow(2 * u - 1, 2)).clamp(0.0, 1.0));
    final r = rxTop + (rx - rxTop) * b;
    return Rect.fromCenter(
      center: Offset(cx, cy + thick * u),
      width: r * 2,
      height: r * 2 * ryTop / rxTop,
    );
  }

  /// Rounded (torus-like) outline: a stack of ellipses whose width follows a
  /// semicircular profile.
  Path get silhouette {
    final p = Path();
    const n = 16;
    for (var i = 0; i <= n; i++) {
      p.addOval(sliceRect(i / n));
    }
    return p;
  }

  double _dripY(double x, double f) {
    final mid = sliceRect(0.3);
    final nx = ((x - cx) / (mid.width / 2)).clamp(-1.0, 1.0);
    final edgeY = mid.center.dy + mid.height / 2 * math.sqrt(1 - nx * nx);
    final wave = 0.5 + 0.5 * math.sin(f * math.pi * 2 * 3.5 + 0.6);
    return edgeY + thick * (0.06 + 0.32 * wave);
  }

  /// Icing: the top face, the rounded shoulder, and a wavy drip over the
  /// front of the side.
  Path get icing {
    final left = cx - rx;
    const steps = 56;
    final drip = Path()..moveTo(left, cy);
    for (var i = 0; i <= steps; i++) {
      final f = i / steps;
      final x = left + f * rx * 2;
      drip.lineTo(x, _dripY(x, f));
    }
    drip.lineTo(cx + rx, cy);
    drip.close();
    return Path.combine(
      PathOperation.intersect,
      silhouette,
      Path.combine(PathOperation.union, Path()..addOval(topRect), drip),
    );
  }

  /// Open path along the lower edge of the icing drip (for an outline).
  Path get dripEdge {
    final left = cx - rx;
    const steps = 56;
    final p = Path();
    for (var i = 0; i <= steps; i++) {
      final f = i / steps;
      final x = left + f * rx * 2;
      final y = _dripY(x, f);
      i == 0 ? p.moveTo(x, y) : p.lineTo(x, y);
    }
    return p;
  }
}

Path _star(Offset c, double r, [double rotation = -math.pi / 2]) {
  final p = Path();
  for (var i = 0; i < 10; i++) {
    final rr = i.isEven ? r : r * 0.45;
    final a = rotation + i * math.pi / 5;
    final pt = Offset(c.dx + math.cos(a) * rr, c.dy + math.sin(a) * rr);
    i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
  }
  return p..close();
}

Path _heart(Offset c, double r) {
  final p = Path()..moveTo(c.dx, c.dy + r * 0.9);
  p.cubicTo(
    c.dx - r * 1.5,
    c.dy,
    c.dx - r * 0.7,
    c.dy - r * 1.1,
    c.dx,
    c.dy - r * 0.35,
  );
  p.cubicTo(
    c.dx + r * 0.7,
    c.dy - r * 1.1,
    c.dx + r * 1.5,
    c.dy,
    c.dx,
    c.dy + r * 0.9,
  );
  return p..close();
}

/// Paints a textured 3D-looking doughnut filling the given square.
class DoughnutPainter extends CustomPainter {
  DoughnutPainter(this.spec, {this.glow = 0});

  final DoughnutSpec spec;

  /// 0..1 selection glow around the doughnut.
  final double glow;

  static const _sprinkleColors = [
    Color(0xFFFF5FA2),
    Color(0xFF2EC4F1),
    Color(0xFFFFD21C),
    Color(0xFF9B5BE0),
    Color(0xFF4CD964),
    Color(0xFFFF8A3D),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final g = DoughnutGeometry(size);
    final s = g.s;
    final sil = g.silhouette;

    if (glow > 0) {
      canvas.drawPath(
        sil,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.85 * glow)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.14),
      );
    }

    // Soft contact shadow.
    canvas.drawPath(
      sil.shift(Offset(s * 0.015, s * 0.045)),
      Paint()
        ..color = const Color(0x40000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.025),
    );

    canvas.save();
    canvas.clipPath(sil);

    // Dough body (visible below the icing): lit in the middle of the
    // bulge, darker towards the bottom and the left/right edges.
    final bounds = sil.getBounds();
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            spec.dough,
            Color.lerp(spec.dough, Colors.white, 0.18)!,
            spec.doughShadow,
          ],
          stops: const [0.0, 0.62, 1.0],
        ).createShader(bounds),
    );
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0x47000000),
            Color(0x00000000),
            Color(0x00000000),
            Color(0x5C000000),
          ],
          stops: [0.0, 0.22, 0.7, 1.0],
        ).createShader(bounds),
    );
    // Soft shine along the front of the dough bulge.
    canvas.drawArc(
      g.sliceRect(0.62).deflate(s * 0.03),
      math.pi * 0.2,
      math.pi * 0.45,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.035
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.28)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.015),
    );

    // Icing: lit from the upper left, darker towards the front/bottom.
    final icing = g.icing;
    final ib = icing.getBounds();
    canvas.drawPath(
      icing,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.55),
          radius: 1.1,
          colors: [spec.highlight, spec.primary, spec.shadow],
          stops: const [0.0, 0.48, 1.0],
        ).createShader(ib),
    );

    // Shade under the drip edge (icing casts onto the dough) + a crisp rim.
    canvas.drawPath(
      g.dripEdge.shift(Offset(0, s * 0.012)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.045
        ..color = const Color(0x40000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.018),
    );
    canvas.drawPath(
      g.dripEdge,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.014
        ..color = spec.shadow.withValues(alpha: 0.8),
    );

    // Ambient occlusion along the bottom of the side.
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00000000), Color(0x00000000), Color(0x55000000)],
          stops: [0.0, 0.7, 1.0],
        ).createShader(bounds),
    );
    canvas.restore();

    // Puffy icing: shade where the surface curves away (outer shoulder and
    // around the hole), so the top reads as a rounded ring.
    canvas.save();
    canvas.clipPath(icing);
    canvas.drawPath(
      sil,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.09
        ..color = spec.shadow.withValues(alpha: 0.55)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.035),
    );
    canvas.drawOval(
      g.holeRect.inflate(s * 0.02),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.07
        ..color = spec.shadow.withValues(alpha: 0.5)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.03),
    );
    canvas.restore();

    // Texture on the top face (not over the hole).
    final face = Path.combine(
      PathOperation.difference,
      Path()..addOval(g.topRect.inflate(s * 0.01)),
      Path()..addOval(g.holeRect.inflate(s * 0.01)),
    );
    canvas.save();
    canvas.clipPath(face);
    _paintTexture(canvas, g);
    canvas.restore();

    // Hole: the far inner wall (icing curling in, then dough going down
    // into shadow) and a lit near lip.
    final hole = g.holeRect;
    canvas.drawOval(
      hole,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(spec.shadow, Colors.black, 0.25)!,
            Color.lerp(spec.doughShadow, Colors.black, 0.45)!,
            Color.lerp(spec.doughShadow, Colors.black, 0.75)!,
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(hole),
    );
    canvas.drawArc(
      hole.deflate(s * 0.004),
      0.2,
      math.pi - 0.4,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.018
        ..strokeCap = StrokeCap.round
        ..color = spec.highlight.withValues(alpha: 0.75),
    );
    canvas.drawOval(
      hole,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.01
        ..color = spec.shadow.withValues(alpha: 0.85),
    );

    // Glossy band along the upper-left of the ring, plus a sharp specular.
    canvas.save();
    canvas.clipPath(face);
    final band = Rect.fromCenter(
      center: Offset(g.cx, g.cy),
      width: g.rxTop * 1.42,
      height: g.ryTop * 1.42,
    );
    canvas.drawArc(
      band,
      math.pi * 1.02,
      math.pi * 0.5,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.07
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.45)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.025),
    );
    canvas.drawArc(
      band,
      math.pi * 1.12,
      math.pi * 0.22,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.022
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.8)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.006),
    );
    canvas.restore();
  }

  void _paintTexture(Canvas canvas, DoughnutGeometry g) {
    final s = g.s;
    final rng = math.Random(spec.texture.index * 31 + 7);
    Offset ringPoint(double a, double k) =>
        Offset(g.cx + math.cos(a) * g.rxTop * k, g.cy + math.sin(a) * g.ryTop * k);

    void rod(Offset p, Color color, double len, double w) {
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(rng.nextDouble() * math.pi);
      final r = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: len, height: w),
        Radius.circular(w / 2),
      );
      canvas.drawRRect(
        r.shift(Offset(0, w * 0.45)),
        Paint()..color = const Color(0x38000000),
      );
      canvas.drawRRect(r, Paint()..color = color);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(0, -w * 0.18),
            width: len * 0.6,
            height: w * 0.3,
          ),
          Radius.circular(w * 0.15),
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.55),
      );
      canvas.restore();
    }

    switch (spec.texture) {
      case DoughnutTexture.starStripes:
        final stripe = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.04
          ..color = spec.shadow.withValues(alpha: 0.55);
        for (final k in const [0.5, 0.64, 0.78, 0.92]) {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(g.cx, g.cy),
              width: g.rxTop * 2 * k,
              height: g.ryTop * 2 * k,
            ),
            stripe,
          );
        }
        for (var i = 0; i < 9; i++) {
          final a = i / 9 * math.pi * 2 + 0.3;
          final k = i.isEven ? 0.57 : 0.85;
          canvas.drawPath(
            _star(ringPoint(a, k), s * 0.036),
            Paint()..color = const Color(0xFFFFE27A),
          );
        }
      case DoughnutTexture.rainbowSprinkles:
        for (var i = 0; i < 18; i++) {
          final a = i / 18 * math.pi * 2 + rng.nextDouble() * 0.3;
          final k = 0.5 + rng.nextDouble() * 0.42;
          rod(
            ringPoint(a, k),
            _sprinkleColors[i % _sprinkleColors.length],
            s * 0.075,
            s * 0.026,
          );
        }
      case DoughnutTexture.polkaDots:
        for (var i = 0; i < 16; i++) {
          final a = i / 16 * math.pi * 2 + rng.nextDouble() * 0.25;
          final k = 0.52 + rng.nextDouble() * 0.4;
          canvas.drawCircle(
            ringPoint(a, k),
            s * (0.014 + rng.nextDouble() * 0.01),
            Paint()..color = Colors.white.withValues(alpha: 0.95),
          );
        }
      case DoughnutTexture.sugarGrain:
        final light = Paint()..color = Colors.white.withValues(alpha: 0.55);
        final dark = Paint()..color = spec.shadow.withValues(alpha: 0.35);
        for (var i = 0; i < 110; i++) {
          final a = rng.nextDouble() * math.pi * 2;
          final k = 0.4 + rng.nextDouble() * 0.58;
          canvas.drawCircle(
            ringPoint(a, k),
            s * 0.006,
            i % 4 == 0 ? dark : light,
          );
        }
      case DoughnutTexture.chocoSprinkles:
        for (var i = 0; i < 14; i++) {
          final a = i / 14 * math.pi * 2 + rng.nextDouble() * 0.3;
          final k = 0.5 + rng.nextDouble() * 0.42;
          rod(ringPoint(a, k), const Color(0xFF5A3418), s * 0.07, s * 0.022);
        }
      case DoughnutTexture.stars:
        for (var i = 0; i < 9; i++) {
          final a = i / 9 * math.pi * 2 + 0.2;
          final k = i.isEven ? 0.6 : 0.86;
          canvas.drawPath(
            _star(ringPoint(a, k), s * 0.04, rng.nextDouble() * 2),
            Paint()..color = Colors.white.withValues(alpha: 0.92),
          );
        }
      case DoughnutTexture.zigzag:
        final zig = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.024
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = const Color(0xFF7A4326);
        final p = Path();
        const n = 28;
        for (var i = 0; i <= n; i++) {
          final a = i / n * math.pi * 2;
          final k = 0.7 + (i.isEven ? 0.14 : -0.14);
          final pt = ringPoint(a, k);
          i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
        }
        canvas.drawPath(p, zig);
      case DoughnutTexture.confetti:
        const cols = [
          Color(0xFFFFD21C),
          Color(0xFFFF5FA2),
          Color(0xFF3FE0E8),
          Colors.white,
        ];
        for (var i = 0; i < 16; i++) {
          final a = i / 16 * math.pi * 2 + rng.nextDouble() * 0.3;
          final k = 0.52 + rng.nextDouble() * 0.4;
          canvas.drawCircle(
            ringPoint(a, k),
            s * 0.018,
            Paint()..color = cols[i % cols.length],
          );
        }
      case DoughnutTexture.hearts:
        for (var i = 0; i < 8; i++) {
          final a = i / 8 * math.pi * 2 + 0.2;
          final k = i.isEven ? 0.6 : 0.86;
          canvas.drawPath(
            _heart(ringPoint(a, k), s * 0.03),
            Paint()
              ..color = i % 3 == 0
                  ? Colors.white.withValues(alpha: 0.95)
                  : const Color(0xFFFF6FA5),
          );
        }
      case DoughnutTexture.swirl:
        final sw = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.026
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFFFFE6C7);
        final p = Path();
        const n = 90;
        for (var i = 0; i <= n; i++) {
          final f = i / n;
          final a = f * math.pi * 2 * 2.4;
          final pt = ringPoint(a, 0.46 + f * 0.46);
          i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
        }
        canvas.drawPath(p, sw);
    }
  }

  @override
  bool shouldRepaint(DoughnutPainter old) =>
      old.spec != spec || old.glow != glow;
}

class DoughnutWidget extends StatelessWidget {
  const DoughnutWidget({
    super.key,
    required this.colorId,
    required this.diameter,
    this.glow = 0,
  });

  final int colorId;
  final double diameter;
  final double glow;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: diameter,
      child: CustomPaint(
        painter: DoughnutPainter(AppColors.doughnut(colorId), glow: glow),
      ),
    );
  }
}

/// Plain dark-glazed doughnut with a "?" for hidden (mystery) doughnuts.
class MysteryDoughnutPainter extends CustomPainter {
  const MysteryDoughnutPainter();

  static const _spec = DoughnutSpec(
    'Mystery',
    Color(0xFF6E5A86),
    Color(0xFFA894C4),
    Color(0xFF2F2540),
    DoughnutTexture.sugarGrain,
    dough: Color(0xFF8C7A9E),
    doughShadow: Color(0xFF4D3F5E),
  );

  @override
  void paint(Canvas canvas, Size size) {
    DoughnutPainter(_spec).paint(canvas, size);
    final g = DoughnutGeometry(size);
    final tp = TextPainter(
      text: TextSpan(
        text: '?',
        style: TextStyle(
          color: Colors.white,
          fontSize: g.s * 0.36,
          fontWeight: FontWeight.w900,
          height: 1,
          shadows: const [Shadow(color: Colors.black45, blurRadius: 2)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    // Over the front (lower) part of the icing, clear of the hole.
    tp.paint(
      canvas,
      Offset(g.cx - tp.width / 2, g.cy + g.ryTop * 0.62 - tp.height / 2),
    );
  }

  @override
  bool shouldRepaint(MysteryDoughnutPainter oldDelegate) => false;
}

class MysteryDoughnutWidget extends StatelessWidget {
  const MysteryDoughnutWidget({super.key, required this.diameter});
  final double diameter;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: diameter,
    child: const CustomPaint(painter: MysteryDoughnutPainter()),
  );
}
