import 'dart:math' as math;

import 'package:flutter/material.dart';

class ConfettiOverlay extends StatefulWidget {
  const ConfettiOverlay({super.key, required this.colors, this.seed = 11});

  final List<Color> colors;
  final int seed;

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  static const double _seconds = 3.6;

  late final AnimationController _controller;
  late final List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    final random = math.Random(widget.seed);
    _particles = List<_Particle>.generate(110, (index) {
      final angle = -math.pi / 2 + (random.nextDouble() - 0.5) * math.pi * 0.95;
      final speed = 380 + random.nextDouble() * 620;
      return _Particle(
        vx: math.cos(angle) * speed,
        vy: math.sin(angle) * speed,
        size: 6 + random.nextDouble() * 7,
        spin: (random.nextDouble() - 0.5) * 12,
        phase: random.nextDouble() * math.pi * 2,
        colorIndex: random.nextInt(widget.colors.length),
        round: random.nextBool(),
        delay: random.nextDouble() * 0.25,
      );
    });
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduced) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _ConfettiPainter(
          progress: _controller,
          particles: _particles,
          colors: widget.colors,
        ),
      ),
    );
  }
}

class _Particle {
  const _Particle({
    required this.vx,
    required this.vy,
    required this.size,
    required this.spin,
    required this.phase,
    required this.colorIndex,
    required this.round,
    required this.delay,
  });

  final double vx;
  final double vy;
  final double size;
  final double spin;
  final double phase;
  final int colorIndex;
  final bool round;
  final double delay;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({
    required this.progress,
    required this.particles,
    required this.colors,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final List<_Particle> particles;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final total = progress.value;
    final origin = Offset(size.width / 2, size.height * 0.42);
    const gravity = 1100.0;
    for (final particle in particles) {
      final t = (total - particle.delay) * _ConfettiOverlayState._seconds;
      if (t <= 0) {
        continue;
      }
      final drag = math.exp(-1.4 * t);
      final x = origin.dx + particle.vx * (1 - drag) / 1.4;
      final y =
          origin.dy +
          particle.vy * (1 - drag) / 1.4 +
          0.5 * gravity * t * t * 0.55;
      if (y > size.height + 30) {
        continue;
      }
      final fade = (1 - ((total - 0.72) / 0.28)).clamp(0.0, 1.0);
      final paint = Paint()
        ..color = colors[particle.colorIndex].withValues(alpha: fade);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(particle.phase + particle.spin * t);
      final flip = math.cos(t * 6 + particle.phase).abs();
      if (particle.round) {
        canvas.drawCircle(Offset.zero, particle.size * 0.5, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: particle.size,
              height: particle.size * 0.6 * (0.3 + flip * 0.7),
            ),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.colors != colors;
}
