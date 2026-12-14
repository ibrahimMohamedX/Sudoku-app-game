import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/brand.dart';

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
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  )..repeat();

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 150,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          RotationTransition(
            turns: _spin,
            child: CustomPaint(
              size: const Size.square(150),
              painter: _Rays(widget.color),
            ),
          ),
          Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.gradient == null ? widget.color : null,
              gradient: widget.gradient,
              border: Border.all(color: Colors.white, width: 5),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: (widget.gradient == null ? widget.color : Brand.indigo)
                      .withValues(alpha: 0.45),
                  blurRadius: 26,
                ),
              ],
            ),
            child: Icon(widget.icon, size: 50, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _Rays extends CustomPainter {
  _Rays(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()..color = color.withValues(alpha: 0.22);
    for (var i = 0; i < 12; i++) {
      canvas.drawArc(rect, i * math.pi / 6, math.pi / 12, true, paint);
    }
  }

  @override
  bool shouldRepaint(_Rays old) => old.color != color;
}
