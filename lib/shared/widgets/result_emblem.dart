import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// The medal at the top of a result card, with a burst behind it.
///
/// The burst is two rings of tapered rays turning against each other over a
/// soft halo, with a few small sparkles that come and go. The rays fade out
/// along their length instead of stopping hard, so the light reads as light in
/// dark mode rather than as flat wedges of colour.
class ResultEmblem extends StatefulWidget {
  const ResultEmblem({
    super.key,
    required this.icon,
    required this.color,
    this.gradient,
  });

  final IconData icon;
  final Color color;
  final Gradient? gradient;

  @override
  State<ResultEmblem> createState() => _ResultEmblemState();
}

class _ResultEmblemState extends State<ResultEmblem>
    with SingleTickerProviderStateMixin {
  static const double _size = 176;

  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 36),
  )..repeat();

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    // In the dark the light is lifted towards white so the rays stay warm and
    // bright instead of turning olive over navy; in the light it stays the
    // medal's own colour, which already sits well on the paper surface.
    final light = dark
        ? Color.lerp(widget.color, Colors.white, 0.4)!
        : widget.color;
    final halo = light.withValues(alpha: dark ? 0.30 : 0.18);
    return SizedBox.square(
      dimension: _size,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          // The glow the rays come out of, painted once behind everything.
          Container(
            width: _size - 4,
            height: _size - 4,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: <Color>[halo, halo.withValues(alpha: 0)],
                stops: const <double>[0.30, 1],
              ),
            ),
          ),
          // A soft bloom of the same rays, blurred and still: this is what
          // makes the burst read as light rather than as shapes.
          CustomPaint(
            size: const Size.square(_size),
            painter: _Burst(
              color: light,
              count: 12,
              innerRadius: 48,
              outerRadius: 90,
              innerWidth: 0.1,
              outerWidth: 0.03,
              alpha: dark ? 0.30 : 0.22,
              blur: 6,
            ),
          ),
          AnimatedBuilder(
            animation: _motion,
            builder: (context, _) {
              final t = _motion.value;
              return Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Transform.rotate(
                    angle: 2 * math.pi * t * 2,
                    child: CustomPaint(
                      size: const Size.square(_size),
                      painter: _Burst(
                        color: light,
                        count: 12,
                        innerRadius: 50,
                        outerRadius: 86,
                        innerWidth: 0.058,
                        outerWidth: 0.005,
                        alpha: dark ? 0.95 : 0.9,
                      ),
                    ),
                  ),
                  Transform.rotate(
                    angle: -2 * math.pi * t * 1.2,
                    child: CustomPaint(
                      size: const Size.square(_size),
                      painter: _Burst(
                        color: light,
                        count: 12,
                        innerRadius: 50,
                        outerRadius: 64,
                        innerWidth: 0.034,
                        outerWidth: 0.006,
                        alpha: dark ? 0.55 : 0.45,
                        offset: math.pi / 12,
                      ),
                    ),
                  ),
                  for (final sparkle in _sparkles)
                    Positioned(
                      left: sparkle.$1,
                      top: sparkle.$2,
                      child: Opacity(
                        opacity: _twinkle(t, sparkle.$4),
                        child: CustomPaint(
                          size: Size.square(sparkle.$3 * 2),
                          painter: _Sparkle(light),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.gradient == null ? widget.color : null,
              gradient: widget.gradient,
              border: Border.all(
                color: dark ? const Color(0xFFFFF6D6) : Colors.white,
                width: 5,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: (widget.gradient == null ? widget.color : light)
                      .withValues(alpha: dark ? 0.55 : 0.35),
                  blurRadius: dark ? 34 : 22,
                  spreadRadius: dark ? 3 : 0,
                ),
              ],
            ),
            child: Icon(widget.icon, size: 50, color: Colors.white),
          ),
        ],
      ),
    );
  }

  /// Four sparkles, each on its own beat so they never blink in unison.
  static const List<(double, double, double, double)> _sparkles =
      <(double, double, double, double)>[
        (44, 18, 8.5, 0),
        (120, 36, 6, 0.35),
        (132, 118, 7.5, 0.6),
      ];

  static double _twinkle(double t, double phase) {
    final wave = math.sin(2 * math.pi * (t * 6 + phase));
    return (0.32 + 0.68 * ((wave + 1) / 2)).clamp(0.0, 1.0);
  }
}

/// One ring of rays, each drawn as a thin wedge that comes to a point and
/// fades out towards its tip.
class _Burst extends CustomPainter {
  _Burst({
    required this.color,
    required this.count,
    required this.innerRadius,
    required this.outerRadius,
    required this.innerWidth,
    required this.outerWidth,
    required this.alpha,
    this.offset = 0,
    this.blur = 0,
  });

  final Color color;
  final int count;
  final double innerRadius;
  final double outerRadius;
  final double innerWidth;
  final double outerWidth;
  final double alpha;
  final double offset;
  final double blur;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final paint = Paint()
      ..isAntiAlias = true
      ..maskFilter = blur > 0 ? MaskFilter.blur(BlurStyle.normal, blur) : null;
    for (var i = 0; i < count; i++) {
      final angle = offset + i * 2 * math.pi / count;
      final inner = color.withValues(alpha: alpha);
      final tip = color.withValues(alpha: 0);
      final path = Path()
        ..moveTo(
          center.dx + math.cos(angle - innerWidth) * innerRadius,
          center.dy + math.sin(angle - innerWidth) * innerRadius,
        )
        ..lineTo(
          center.dx + math.cos(angle + innerWidth) * innerRadius,
          center.dy + math.sin(angle + innerWidth) * innerRadius,
        )
        ..lineTo(
          center.dx + math.cos(angle + outerWidth) * outerRadius,
          center.dy + math.sin(angle + outerWidth) * outerRadius,
        )
        ..lineTo(
          center.dx + math.cos(angle - outerWidth) * outerRadius,
          center.dy + math.sin(angle - outerWidth) * outerRadius,
        )
        ..close();
      paint.shader = ui.Gradient.linear(
        Offset(
          center.dx + math.cos(angle) * innerRadius,
          center.dy + math.sin(angle) * innerRadius,
        ),
        Offset(
          center.dx + math.cos(angle) * outerRadius,
          center.dy + math.sin(angle) * outerRadius,
        ),
        <Color>[inner, tip],
      );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_Burst old) =>
      old.color != color ||
      old.count != count ||
      old.innerRadius != innerRadius ||
      old.outerRadius != outerRadius ||
      old.innerWidth != innerWidth ||
      old.outerWidth != outerWidth ||
      old.alpha != alpha ||
      old.offset != offset ||
      old.blur != blur;
}

/// A four-pointed sparkle: two slim diamonds crossed at the middle.
class _Sparkle extends CustomPainter {
  _Sparkle(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final w = r * 0.3;
    final c = size.center(Offset.zero);
    final paint = Paint()..color = color;
    for (final turn in <double>[0, math.pi / 2]) {
      final dx = math.cos(turn);
      final dy = math.sin(turn);
      final path = Path()
        ..moveTo(c.dx - dx * r, c.dy - dy * r)
        ..lineTo(c.dx + dy * w, c.dy - dx * w)
        ..lineTo(c.dx + dx * r, c.dy + dy * r)
        ..lineTo(c.dx - dy * w, c.dy + dx * w)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_Sparkle old) => old.color != color;
}
