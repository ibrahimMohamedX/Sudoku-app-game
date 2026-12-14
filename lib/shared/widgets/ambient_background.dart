import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/brand.dart';
import '../theme/sudoku_palette.dart';

/// The canvas: a cool blue wash with the icon's colours drifting through it.
/// Calm enough to read a grid on, alive enough not to feel dead.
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
            top: -160,
            left: -130,
            child: _Orb(
              size: 400,
              color: Brand.blue.withValues(
                alpha: palette.isDark ? 0.22 : 0.20,
              ),
            ),
          ),
          Positioned(
            top: 120,
            right: -170,
            child: _Orb(
              size: 420,
              color: Brand.violet.withValues(
                alpha: palette.isDark ? 0.20 : 0.14,
              ),
            ),
          ),
          Positioned(
            bottom: -190,
            left: -60,
            child: _Orb(
              size: 400,
              color: Brand.cyan.withValues(
                alpha: palette.isDark ? 0.14 : 0.18,
              ),
            ),
          ),
          Positioned(
            bottom: 40,
            right: -30,
            child: _Orb(
              size: 220,
              color: Brand.yellow.withValues(
                alpha: palette.isDark ? 0.10 : 0.16,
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
    duration: const Duration(seconds: 26),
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
            Brand.blue,
            Brand.violet,
            Brand.cyan,
            Brand.yellow,
            Brand.orange,
          ], palette.isDark ? 0.22 : 0.14),
        ),
      ),
    );
  }
}

class _DriftPainter extends CustomPainter {
  _DriftPainter(this.motion, this.colors, this.alpha) : super(repaint: motion);

  final Animation<double> motion;
  final List<Color> colors;
  final double alpha;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 14; i++) {
      final progress = (motion.value * (1 + i % 3) + i * 0.137) % 1;
      final side = 24.0 + i % 4 * 10;
      canvas.save();
      canvas.translate(
        (i * 0.618 % 1) * size.width +
            math.sin(progress * math.pi * 4 + i) * 20,
        size.height + side - progress * (size.height + side * 2),
      );
      canvas.rotate(math.sin(progress * math.pi * 2 + i) * 0.55);
      // Rounded tiles, like the icon's squares, not plain circles.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: side,
            height: side * 0.92,
          ),
          Radius.circular(side * 0.32),
        ),
        Paint()..color = colors[i % colors.length].withValues(alpha: alpha),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_DriftPainter old) {
    return old.colors.first != colors.first || old.alpha != alpha;
  }
}
