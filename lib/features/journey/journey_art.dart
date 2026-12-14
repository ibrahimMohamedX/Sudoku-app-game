import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../shared/theme/brand.dart';

const double tileHeight = 140;

double nodeX(double stage) => 0.5 + 0.28 * math.sin(stage * 0.95);

/// The four level identities, pulled into the brand's tonal range: same hues
/// as before, less pastel, so a green level and a crimson level sit next to a
/// blue header without fighting it. (sky, land, deep)
const List<(Color, Color, Color)> zoneColors = <(Color, Color, Color)>[
  (Color(0xFFE7F2EC), Color(0xFF2FA37C), Color(0xFF0E6B52)),
  (Color(0xFFE6EDFB), Color(0xFF4C7BE0), Color(0xFF1E3F9E)),
  (Color(0xFFF7EEDC), Color(0xFFD89A3C), Color(0xFF8A5A12)),
  (Color(0xFFF6E6EA), Color(0xFFC2455F), Color(0xFF6B1630)),
];

/// One tile of the map: the trail, the scenery and the zone tint. No sky
/// field any more, the app's own canvas runs behind the whole screen.
class SegmentPainter extends CustomPainter {
  SegmentPainter(this.stage, this.open, this.motion, {this.isDark = false})
    : super(repaint: motion);

  final int stage;
  final bool open;
  final bool isDark;
  final Animation<double> motion;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final zone = stage ~/ 10;
    final (_, land, deep) = zoneColors[zone];
    canvas.clipRect(Offset.zero & size);

    final side = nodeX(stage.toDouble()) > 0.5 ? 0.17 : 0.83;
    scenery(canvas, Offset(w * side, h * 0.78), zone, land, deep);

    final path = Path();
    for (var i = 0; i <= 16; i++) {
      final t = i / 16;
      final point = Offset(w * nodeX(stage - 0.5 + t), h * (1 - t));
      i == 0
          ? path.moveTo(point.dx, point.dy)
          : path.lineTo(point.dx, point.dy);
    }
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // the trail: a soft path with a hairline edge, and a thinner line down
    // the middle that takes the level's colour once the stage is open. On the
    // dark canvas the trail is a quiet raised ribbon, never a white glare.
    final edge = isDark ? const Color(0xFF28325F) : Brand.hairline;
    final core = isDark ? const Color(0xFF3B4A85) : Brand.paper;
    canvas.drawPath(path, stroke..strokeWidth = 26..color = edge);
    canvas.drawPath(path, stroke..strokeWidth = 20..color = core);
    canvas.drawPath(
      path,
      stroke
        ..strokeWidth = 10
        ..color = open ? land.withValues(alpha: isDark ? 0.95 : 0.85) : edge,
    );

    if (stage % 3 == 1) {
      final x = (motion.value + stage * 0.17) % 1 * (w + 140) - 70;
      final cloud = Paint()
        ..color = Colors.white.withValues(alpha: isDark ? 0.10 : 0.55);
      for (final (dx, dy, r) in <(double, double, double)>[
        (0, 0, 16),
        (20, -7, 21),
        (42, 0, 16),
      ]) {
        canvas.drawCircle(Offset(x + dx, 26 + dy), r, cloud);
      }
    }
  }

  void scenery(Canvas canvas, Offset at, int zone, Color land, Color deep) {
    final fill = Paint()..color = land;
    final dark = Paint()..color = deep;
    void triangle(double dx, double width, double height, Paint paint) {
      canvas.drawPath(
        Path()
          ..moveTo(at.dx + dx - width / 2, at.dy)
          ..lineTo(at.dx + dx, at.dy - height)
          ..lineTo(at.dx + dx + width / 2, at.dy)
          ..close(),
        paint,
      );
    }

    canvas.drawOval(
      Rect.fromCenter(center: at, width: 120, height: 26),
      Paint()..color = land.withValues(alpha: 0.18),
    );
    final sway = math.sin((motion.value * 8 + stage) * math.pi) * 2;
    switch (zone) {
      case 0:
        for (final (dx, r) in <(double, double)>[(-22, 22), (20, 30)]) {
          canvas.drawRect(
            Rect.fromLTWH(at.dx + dx - 4, at.dy - 26, 8, 26),
            dark,
          );
          final top = Offset(at.dx + dx + sway, at.dy - 26 - r * 0.7);
          canvas.drawCircle(top, r, fill);
          canvas.drawCircle(
            top.translate(-6, -6),
            r * 0.45,
            Paint()..color = land.withValues(alpha: 0.45),
          );
        }
      case 1:
        triangle(-18, 80, 68, fill);
        triangle(24, 70, 92, dark);
        triangle(24, 24, 31, Paint()..color = Brand.paper);
      case 2:
        canvas.drawCircle(
          at.translate(30, -72),
          16,
          Paint()..color = Brand.yellow.withValues(alpha: 0.85),
        );
        triangle(-10, 110, 52, fill);
        final cactus = Paint()
          ..color = deep
          ..strokeWidth = 9
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          at.translate(30, 0),
          at.translate(30, -46),
          cactus,
        );
        canvas.drawLine(
          at.translate(30, -24),
          at.translate(44 + sway, -34),
          cactus,
        );
      default:
        triangle(0, 110, 80, dark);
        for (var i = 0; i < 3; i++) {
          final rise = (motion.value * 6 + i / 3) % 1;
          canvas.drawCircle(
            at.translate(math.sin(rise * 6) * 8, -80 - rise * 34),
            7 * (1 - rise) + 2,
            Paint()..color = land.withValues(alpha: 1 - rise),
          );
        }
    }
  }

  @override
  bool shouldRepaint(SegmentPainter old) =>
      old.stage != stage || old.open != open || old.isDark != isDark;
}

/// The same scenery in a circle, for the home screen's level tiles.
class SceneryPainter extends CustomPainter {
  const SceneryPainter(this.zone, {this.isDark = false});

  final int zone;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final (sky, land, deep) = zoneColors[zone];
    canvas.clipPath(Path()..addOval(Offset.zero & size));
    canvas.drawColor(
      isDark ? Color.lerp(sky, Brand.inkDark, 0.58)! : sky,
      BlendMode.srcOver,
    );
    canvas.scale(size.width / 120);
    SegmentPainter(
      zone * 10,
      true,
      kAlwaysDismissedAnimation,
      isDark: isDark,
    ).scenery(
      canvas,
      const Offset(60, 104),
      zone,
      isDark ? Color.lerp(land, Colors.white, 0.18)! : land,
      deep,
    );
  }

  @override
  bool shouldRepaint(SceneryPainter old) =>
      old.zone != zone || old.isDark != isDark;
}
