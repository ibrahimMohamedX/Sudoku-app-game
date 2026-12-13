import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/sudoku_palette.dart';

class AmbientBackground extends StatelessWidget {
  const AmbientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(gradient: palette.backgroundGradient),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Positioned(
            top: -140,
            left: -120,
            child: _Orb(
              size: 360,
              color: palette.accent.withValues(
                alpha: palette.isDark ? 0.16 : 0.12,
              ),
            ),
          ),
          Positioned(
            bottom: -170,
            right: -140,
            child: _Orb(
              size: 420,
              color: palette.saffron.withValues(
                alpha: palette.isDark ? 0.11 : 0.14,
              ),
            ),
          ),
          const Positioned.fill(child: _Drift()),
          child,
        ],
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: <Color>[color, color.withValues(alpha: 0)],
            ),
          ),
        ),
      ),
    );
  }
}

class _Drift extends StatefulWidget {
  const _Drift();

  @override
  State<_Drift> createState() => _DriftState();
}

class _DriftState extends State<_Drift> with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 28),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context)
        ? _motion.stop()
        : _motion.repeat();
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _DriftPainter(_motion, <Color>[
            palette.accent,
            palette.saffron,
            palette.success,
            palette.error,
          ]),
        ),
      ),
    );
  }
}

class _DriftPainter extends CustomPainter {
  _DriftPainter(this.motion, this.colors) : super(repaint: motion);

  final Animation<double> motion;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 16; i++) {
      final progress = (motion.value * (1 + i % 3) + i * 0.137) % 1;
      final side = 22.0 + i % 4 * 9;
      canvas.save();
      canvas.translate(
        (i * 0.618 % 1) * size.width +
            math.sin(progress * math.pi * 4 + i) * 18,
        size.height + side - progress * (size.height + side * 2),
      );
      canvas.rotate(math.sin(progress * math.pi * 2 + i) * 0.5);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCircle(center: Offset.zero, radius: side / 2),
          Radius.circular(side * 0.3),
        ),
        Paint()..color = colors[i % colors.length].withValues(alpha: 0.2),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_DriftPainter old) => old.colors.first != colors.first;
}
