import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/theme.dart';

class AppBackdrop extends StatefulWidget {
  const AppBackdrop({
    super.key,
    required this.child,
    this.animate = true,
    this.intensity = 1,
    this.period = const Duration(seconds: 18),
  });

  final Widget child;
  final bool animate;
  final double intensity;
  final Duration period;

  @override
  State<AppBackdrop> createState() => _AppBackdropState();
}

class _AppBackdropState extends State<AppBackdrop>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = AppMotion.reduced(context);
    _sync();
  }

  @override
  void didUpdateWidget(covariant AppBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (widget.animate && !_reduced) {
      final controller = _controller ??= AnimationController(
        vsync: this,
        duration: widget.period,
      );
      controller.duration = widget.period;
      controller.repeat();
    } else {
      _controller?.stop();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final effects = context.effects;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        RepaintBoundary(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _AuroraPainter(
                progress: widget.animate && !_reduced ? _controller : null,
                base: palette.background,
                colors: effects.auroraColors,
                alpha: (palette.isDark ? 0.26 : 0.20) * widget.intensity,
              ),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _AuroraPainter extends CustomPainter {
  _AuroraPainter({
    required this.progress,
    required this.base,
    required this.colors,
    required this.alpha,
  }) : super(repaint: progress);

  final Animation<double>? progress;
  final Color base;
  final List<Color> colors;
  final double alpha;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = base);
    final t = progress?.value ?? 0.25;
    final reach = size.longestSide * 0.62;
    final count = colors.length;
    for (var i = 0; i < count; i++) {
      final phase = t * 2 * math.pi + i * 1.7;
      final center = Offset(
        size.width * (i.isEven ? 0.22 : 0.78) +
            math.sin(phase + i) * size.width * 0.12,
        size.height * (0.12 + 0.76 * (i / (count - 1))) +
            math.cos(phase * 0.8) * size.height * 0.07,
      );
      canvas.drawCircle(
        center,
        reach,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              colors[i].withValues(alpha: alpha),
              colors[i].withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: reach)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AuroraPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.base != base ||
        !identical(oldDelegate.colors, colors) ||
        oldDelegate.alpha != alpha;
  }
}
