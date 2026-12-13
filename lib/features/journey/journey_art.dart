import 'dart:math' as math;

import 'package:flutter/material.dart';

const double tileHeight = 140;

double nodeX(double stage) => 0.5 + 0.28 * math.sin(stage * 0.95);

const List<(Color, Color, Color)> zoneColors = <(Color, Color, Color)>[
  (Color(0xFFBDEBD0), Color(0xFF52B788), Color(0xFF2D6A4F)),
  (Color(0xFFBBD8FF), Color(0xFF7B93D1), Color(0xFF3D5A99)),
  (Color(0xFFFFE3AE), Color(0xFFE9A23B), Color(0xFF9C6115)),
  (Color(0xFFF7B7C3), Color(0xFFB23A55), Color(0xFF5C1A33)),
];

class SegmentPainter extends CustomPainter {
  SegmentPainter(this.stage, this.open, this.motion) : super(repaint: motion);

  final int stage;
  final bool open;
  final Animation<double> motion;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final zone = stage ~/ 10;
    final (sky, land, deep) = zoneColors[zone];
    final next = zoneColors[math.min(3, (stage + 1) ~/ 10)].$1;
    final rect = Offset.zero & size;
    canvas.clipRect(rect);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: <Color>[sky, Color.lerp(sky, next, 0.9)!],
        ).createShader(rect),
    );
    final side = nodeX(stage.toDouble()) > 0.5 ? 0.17 : 0.83;
    scenery(canvas, Offset(w * side, h * 0.8), zone, land, deep);
    final path = Path();
    for (var i = 0; i <= 16; i++) {
      final t = i / 16;
      final point = Offset(w * nodeX(stage - 0.5 + t), h * (1 - t));
      i == 0
          ? path.moveTo(point.dx, point.dy)
          : path.lineTo(point.dx, point.dy);
    }
    final road = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, road..strokeWidth = 30..color = deep);
    canvas.drawPath(
      path,
      road
        ..strokeWidth = 22
        ..color = open ? const Color(0xFFFFF4D6) : const Color(0xFFD5D3CC),
    );
    if (stage % 3 == 1) {
      final x = (motion.value + stage * 0.17) % 1 * (w + 140) - 70;
      final cloud = Paint()..color = Colors.white.withValues(alpha: 0.75);
      for (final (dx, dy, r) in <(double, double, double)>[
        (0, 0, 18),
        (22, -8, 24),
        (46, 0, 18),
      ]) {
        canvas.drawCircle(Offset(x + dx, 28 + dy), r, cloud);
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
      Rect.fromCenter(center: at, width: 130, height: 30),
      Paint()..color = land.withValues(alpha: 0.5),
    );
    final sway = math.sin((motion.value * 8 + stage) * math.pi) * 2;
    switch (zone) {
      case 0:
        for (final (dx, r) in <(double, double)>[(-22, 22), (20, 30)]) {
          canvas.drawRect(Rect.fromLTWH(at.dx + dx - 4, at.dy - 26, 8, 26), dark);
          final top = Offset(at.dx + dx + sway, at.dy - 26 - r * 0.7);
          canvas.drawCircle(top, r, fill);
          canvas.drawCircle(top.translate(-6, -6), r * 0.45, Paint()..color = const Color(0xFF95D5B2));
        }
      case 1:
        triangle(-18, 80, 68, fill);
        triangle(24, 70, 92, dark);
        triangle(24, 24, 31, Paint()..color = Colors.white);
      case 2:
        canvas.drawCircle(at.translate(30, -72), 16, Paint()..color = const Color(0xFFFFC145));
        triangle(-10, 110, 52, fill);
        final cactus = Paint()
          ..color = const Color(0xFF4C7A45)
          ..strokeWidth = 9
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(at.translate(30, 0), at.translate(30, -46), cactus);
        canvas.drawLine(at.translate(30, -24), at.translate(44 + sway, -34), cactus);
      default:
        triangle(0, 110, 80, dark);
        for (var i = 0; i < 3; i++) {
          final rise = (motion.value * 6 + i / 3) % 1;
          canvas.drawCircle(
            at.translate(math.sin(rise * 6) * 8, -80 - rise * 34),
            7 * (1 - rise) + 2,
            Paint()..color = const Color(0xFFFF7A45).withValues(alpha: 1 - rise),
          );
        }
    }
  }

  @override
  bool shouldRepaint(SegmentPainter old) =>
      old.stage != stage || old.open != open;
}

class SceneryPainter extends CustomPainter {
  const SceneryPainter(this.zone);

  final int zone;

  @override
  void paint(Canvas canvas, Size size) {
    final (sky, land, deep) = zoneColors[zone];
    canvas.clipPath(Path()..addOval(Offset.zero & size));
    canvas.drawColor(sky, BlendMode.srcOver);
    canvas.scale(size.width / 120);
    SegmentPainter(zone * 10, true, kAlwaysDismissedAnimation).scenery(
      canvas,
      const Offset(60, 104),
      zone,
      land,
      deep,
    );
  }

  @override
  bool shouldRepaint(SceneryPainter old) => old.zone != zone;
}
