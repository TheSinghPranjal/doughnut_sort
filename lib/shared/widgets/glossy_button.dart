import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Rounded glossy lavender button with optional red usage badge.
class GlossyIconButton extends StatefulWidget {
  const GlossyIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 56,
    this.badge,
    this.enabled = true,
    this.label,
    this.semanticLabel,
  });

  final IconData icon;
  final VoidCallback onTap;
  final double size;
  final int? badge;
  final bool enabled;
  final String? label;
  final String? semanticLabel;

  @override
  State<GlossyIconButton> createState() => _GlossyIconButtonState();
}

class _GlossyIconButtonState extends State<GlossyIconButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    final enabled = widget.enabled;
    final button = AnimatedScale(
      scale: _down ? 0.9 : 1,
      duration: const Duration(milliseconds: 90),
      child: Opacity(
        opacity: enabled ? 1 : 0.45,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: s,
              height: s,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(s * 0.3),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: enabled
                      ? const [AppColors.buttonTop, AppColors.buttonBottom]
                      : const [Color(0xFFC9A79C), Color(0xFF9C7A70)],
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.35),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.45),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                  if (enabled)
                    BoxShadow(
                      color: AppColors.buttonTop.withValues(alpha: 0.35),
                      blurRadius: 14,
                    ),
                ],
              ),
              child: Stack(
                children: [
                  // Gloss band.
                  Positioned(
                    left: s * 0.1,
                    right: s * 0.1,
                    top: s * 0.06,
                    height: s * 0.38,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(s * 0.22),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withValues(alpha: 0.45),
                            Colors.white.withValues(alpha: 0.02),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Center(
                    child: Icon(
                      widget.icon,
                      color: Colors.white,
                      size: s * 0.52,
                      shadows: const [
                        Shadow(
                          color: Colors.black38,
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (widget.badge != null)
              Positioned(
                right: -s * 0.12,
                top: -s * 0.12,
                child: Container(
                  constraints: BoxConstraints(
                    minWidth: s * 0.4,
                    minHeight: s * 0.4,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: widget.badge! > 0
                        ? AppColors.badge
                        : const Color(0xFF9C7A70),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.6),
                  ),
                  child: Text(
                    '${widget.badge}',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: s * 0.22,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel ?? widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            button,
            if (widget.label != null) ...[
              const SizedBox(height: 6),
              Text(
                widget.label!,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Wide pill button for popups and the home screen.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.colors = const [Color(0xFF6BE38F), Color(0xFF21A65A)],
    this.height = 54,
    this.fontSize = 20,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final List<Color> colors;
  final double height;
  final double fontSize;

  static const purple = [AppColors.buttonTop, AppColors.buttonBottom];
  static const red = [Color(0xFFFF7A86), Color(0xFFD62840)];

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(height / 2);
    final lip = Color.lerp(colors.last, Colors.black, 0.28)!;
    // Shadow and the raised bottom lip live outside the Material so they are
    // not clipped to the button's rectangle.
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(color: lip, offset: const Offset(0, 5)),
          BoxShadow(
            color: colors.last.withValues(alpha: 0.45),
            blurRadius: 14,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Ink(
            height: height,
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.lerp(colors.first, Colors.white, 0.12)!,
                  ...colors,
                ],
                stops: const [0.0, 0.45, 1.0],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.65),
                width: 2,
              ),
            ),
            child: Stack(
              children: [
                // Top gloss.
                Positioned(
                  left: height * 0.35,
                  right: height * 0.35,
                  top: 4,
                  height: height * 0.32,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(height),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.55),
                          Colors.white.withValues(alpha: 0.05),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, color: Colors.white, size: fontSize * 1.2),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          label,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: fontSize,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                            shadows: const [
                              Shadow(
                                color: Colors.black26,
                                blurRadius: 3,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
