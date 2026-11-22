import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

/// Shared doughnut geometry, expressed as fractions of the square box (side
/// `s`) the doughnut is drawn in. The doughnut is vertically centered in the
/// box: face ellipse + side thickness.
class DoughnutGeometry {
  DoughnutGeometry(Size size) : s = size.shortestSide, cx = size.width / 2 {
    cy = size.height / 2 - thick / 2;
  }

  final double s;
  final double cx;
  late final double cy;

  double get rx => s * 0.49;
  double get ry => s * 0.30;
  double get thick => s * 0.18;
  double get holeRx => s * 0.165;
  double get holeRy => s * 0.095;

  /// Total drawn height ([ry]*2 + [thick]) as a fraction of [s].
  static const heightFactor = 0.78;

  Rect get topRect =>
      Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2);
  Rect get bottomRect => topRect.shift(Offset(0, thick));
  Rect get holeRect => Rect.fromCenter(
    center: Offset(cx, cy + s * 0.012),
    width: holeRx * 2,
    height: holeRy * 2,
  );

  Path get silhouette => Path()
    ..addOval(topRect)
    ..addOval(bottomRect)
    ..addRect(Rect.fromLTRB(cx - rx, cy, cx + rx, cy + thick));

  /// Icing: the whole top face plus a wavy drip over the front of the side.
  Path get icing {
    final left = cx - rx;
    const steps = 48;
    final drip = Path()..moveTo(left, cy);
    for (var i = 0; i <= steps; i++) {
      final f = i / steps;
      final x = left + f * rx * 2;
      final nx = ((x - cx) / rx).clamp(-1.0, 1.0);
      final edgeY = cy + ry * math.sqrt(1 - nx * nx);
      final wave = 0.5 + 0.5 * math.sin(f * math.pi * 2 * 3.5 + 0.6);
      drip.lineTo(x, edgeY + thick * (0.32 + 0.30 * wave));
    }
    drip.lineTo(cx + rx, cy);
    drip.close();
    return Path.combine(PathOperation.union, Path()..addOval(topRect), drip);
  }

  /// Open path along the lower edge of the icing drip (for an outline).
  Path get dripEdge {
    final left = cx - rx;
    const steps = 48;
    final p = Path();
    for (var i = 0; i <= steps; i++) {
      final f = i / steps;
      final x = left + f * rx * 2;
      final nx = ((x - cx) / rx).clamp(-1.0, 1.0);
      final edgeY = cy + ry * math.sqrt(1 - nx * nx);
      final wave = 0.5 + 0.5 * math.sin(f * math.pi * 2 * 3.5 + 0.6);
      final y = edgeY + thick * (0.32 + 0.30 * wave);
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

    // Dough body (visible below the icing).
    final bounds = sil.getBounds();
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [spec.dough, spec.doughShadow],
        ).createShader(bounds),
    );

    // Icing: lit from the upper left, darker towards the front/bottom.
    final icing = g.icing;
    final ib = icing.getBounds();
    canvas.drawPath(
      icing,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.7),
          radius: 1.15,
          colors: [spec.highlight, spec.primary, spec.shadow],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(ib),
    );

    // Outline of the drip edge + a soft shade just below it on the dough.
    canvas.drawPath(
      g.dripEdge,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.05
        ..color = const Color(0x33000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.02),
    );
    canvas.drawPath(
      g.dripEdge.shift(Offset(0, -s * 0.004)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.012
        ..color = spec.shadow.withValues(alpha: 0.75),
    );

    // Ambient occlusion along the bottom of the side.
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00000000), Color(0x00000000), Color(0x40000000)],
          stops: [0.0, 0.6, 1.0],
        ).createShader(bounds),
    );
    canvas.restore();

    // Texture on the top face (not over the hole).
    final face = Path.combine(
      PathOperation.difference,
      Path()..addOval(g.topRect),
      Path()..addOval(g.holeRect),
    );
    canvas.save();
    canvas.clipPath(face);
    _paintTexture(canvas, g);
    canvas.restore();

    // Hole: dark inside wall with a lit lower lip.
    final hole = g.holeRect;
    canvas.drawOval(
      hole,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -0.5),
          colors: [
            Color.lerp(spec.shadow, Colors.black, 0.65)!,
            Color.lerp(spec.shadow, Colors.black, 0.35)!,
          ],
        ).createShader(hole),
    );
    canvas.drawArc(
      hole.deflate(s * 0.004),
      0.25,
      math.pi - 0.5,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.016
        ..strokeCap = StrokeCap.round
        ..color = spec.highlight.withValues(alpha: 0.7),
    );
    canvas.drawOval(
      hole,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.012
        ..color = spec.shadow.withValues(alpha: 0.8),
    );

    // Glossy highlight on the upper-left of the icing.
    canvas.save();
    canvas.clipPath(face);
    final hl = Rect.fromCenter(
      center: Offset(g.cx - g.rx * 0.45, g.cy - g.ry * 0.5),
      width: g.rx * 0.9,
      height: g.ry * 0.34,
    );
    canvas.translate(hl.center.dx, hl.center.dy);
    canvas.rotate(-0.28);
    canvas.translate(-hl.center.dx, -hl.center.dy);
    canvas.drawOval(
      hl,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.5)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.025),
    );
    canvas.restore();
  }

  void _paintTexture(Canvas canvas, DoughnutGeometry g) {
    final s = g.s;
    final rng = math.Random(spec.texture.index * 31 + 7);
    Offset ringPoint(double a, double k) =>
        Offset(g.cx + math.cos(a) * g.rx * k, g.cy + math.sin(a) * g.ry * k);

    void rod(Offset p, Color color, double len, double w) {
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(rng.nextDouble() * math.pi);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: len, height: w),
          Radius.circular(w / 2),
        ),
        Paint()..color = color,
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
              width: g.rx * 2 * k,
              height: g.ry * 2 * k,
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
      Offset(g.cx - tp.width / 2, g.cy + g.ry * 0.62 - tp.height / 2),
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
