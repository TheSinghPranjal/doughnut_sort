import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/animations/sparkle_painter.dart';
import '../../../game/presentation/widgets/doughnut_stand_widget.dart';
import '../../../game/presentation/widgets/doughnut_widget.dart';

/// Home hero: three doughnut stands (one doughnut floating up, animated) and
/// the "Doughnut Sort / Puzzle Game" title on a ribbon.
class HomeLogo extends StatefulWidget {
  const HomeLogo({super.key});

  @override
  State<HomeLogo> createState() => _HomeLogoState();
}

class _HomeLogoState extends State<HomeLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Stands(animation: _c),
        const SizedBox(height: 10),
        const _TitleBanner(),
      ],
    );
  }
}

class _Stands extends StatelessWidget {
  const _Stands({required this.animation});
  final Animation<double> animation;

  static const _stands = [
    [0, 1, 3],
    [3, 4, 4, 1],
    [2, 0, 5],
  ];
  static const d = 96.0; // doughnut diameter
  static const standW = d * 1.18;
  static const standH = d * 2.9;
  static const gap = 10.0;
  static const _w = 3 * standW + 2 * gap;
  static const _h = standH + d * 1.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _w,
      height: _h,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          final t = Curves.easeInOut.transform(animation.value);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _SparkleFx(t, Offset(_w / 2, d * 0.5)),
                ),
              ),
              for (var i = 0; i < _stands.length; i++)
                Positioned(
                  left: i * (standW + gap),
                  bottom: 0,
                  child: DoughnutStandWidget(
                    width: standW,
                    height: standH,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        for (var j = 0; j < _stands[i].length; j++)
                          Positioned(
                            left: (standW - d) / 2,
                            bottom: d * 0.18 - d * 0.11 + j * d * 0.52,
                            child: (i == 1 && j == _stands[i].length - 1)
                                ? Transform.translate(
                                    offset: Offset(0, -d * (0.75 + t * 0.2)),
                                    child: DoughnutWidget(
                                      colorId: _stands[i][j],
                                      diameter: d,
                                      glow: 0.7,
                                    ),
                                  )
                                : DoughnutWidget(
                                    colorId: _stands[i][j],
                                    diameter: d,
                                  ),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Sparkles + a motion swoosh around the floating doughnut.
class _SparkleFx extends CustomPainter {
  _SparkleFx(this.t, this.center);
  final double t;
  final Offset center;

  @override
  void paint(Canvas canvas, Size size) {
    final white = Paint()..color = Colors.white.withValues(alpha: 0.9);
    void spark(Offset o, double r, double phase) {
      final k = 0.65 + 0.35 * math.sin((t + phase) * math.pi);
      canvas.drawPath(SparklePainter.star(o, r * k), white);
    }

    spark(center + const Offset(-105, -10), 11, 0.0);
    spark(center + const Offset(105, 35), 13, 0.4);
    spark(center + const Offset(78, 65), 6, 0.8);
    spark(center + const Offset(-72, 70), 5, 0.2);

    final swoosh = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.55);
    for (var i = 0; i < 3; i++) {
      swoosh.strokeWidth = 3.0 - i;
      canvas.drawArc(
        Rect.fromCenter(
          center: center + Offset(-62.0 - i * 8, 62),
          width: 120.0 + i * 16,
          height: 130.0 + i * 16,
        ),
        math.pi * 0.62,
        math.pi * 0.55,
        false,
        swoosh,
      );
    }
    // Yellow shine dashes.
    final dash = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 5
      ..color = const Color(0xFFFFD21C);
    for (var i = 0; i < 3; i++) {
      final a = -0.9 + i * 0.28;
      final p0 = center + Offset(math.cos(a) * 88, math.sin(a) * 88 - 10);
      final p1 = center + Offset(math.cos(a) * 104, math.sin(a) * 104 - 10);
      canvas.drawLine(p0, p1, dash);
    }
  }

  @override
  bool shouldRepaint(_SparkleFx old) => old.t != t;
}

List<Shadow> _outline(Color c, double w) => [
  for (var i = 0; i < 12; i++)
    Shadow(
      color: c,
      offset: Offset(
        math.cos(i * math.pi / 6) * w,
        math.sin(i * math.pi / 6) * w,
      ),
    ),
  Shadow(
    color: Colors.black.withValues(alpha: 0.35),
    offset: Offset(0, w * 1.8),
    blurRadius: 4,
  ),
];

class _TitleBanner extends StatelessWidget {
  const _TitleBanner();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 360,
      height: 196,
      child: Stack(
        alignment: Alignment.topCenter,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 50,
            left: 0,
            right: 0,
            height: 84,
            child: const CustomPaint(painter: _RibbonPainter()),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'DOUGHNUT',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 50,
                      shadows: _outline(const Color(0xFFE23A7E), 3),
                    ),
                  ),
                  const TextSpan(text: '\n'),
                  TextSpan(
                    text: 'SORT',
                    style: TextStyle(
                      color: const Color(0xFFFFD21C),
                      fontSize: 58,
                      shadows: _outline(const Color(0xFFD1431B), 3.2),
                    ),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                height: 0.98,
                letterSpacing: 1,
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1D0),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFF3D9A4), width: 2),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x40000000),
                    blurRadius: 5,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: const Text(
                '•  PUZZLE GAME  •',
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pink stitched ribbon with swallow-tail ends.
class _RibbonPainter extends CustomPainter {
  const _RibbonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final notch = h * 0.32;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w - notch, h / 2)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..lineTo(notch, h / 2)
      ..close();
    canvas.drawPath(
      path.shift(const Offset(0, 5)),
      Paint()..color = const Color(0x40000000),
    );
    final rect = Offset.zero & size;
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFF5C9A), Color(0xFFE02A74)],
        ).createShader(rect),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = const Color(0xFFFF8DBA),
    );
    // Dashed stitching.
    final stitch = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = Colors.white.withValues(alpha: 0.85);
    final inset = h * 0.16;
    for (final y in [inset, h - inset]) {
      var x = notch * 0.6 + 6;
      while (x < w - notch * 0.6 - 6) {
        canvas.drawLine(Offset(x, y), Offset(x + 7, y), stitch);
        x += 12;
      }
    }
  }

  @override
  bool shouldRepaint(_RibbonPainter oldDelegate) => false;
}
