import 'package:flutter/material.dart';

import '../../theme/app_durations.dart';
import '../../theme/app_motion.dart';

class AppReveal extends StatefulWidget {
  const AppReveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = AppDurations.slow,
    this.slide = const Offset(0, 16),
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset slide;

  @override
  State<AppReveal> createState() => _AppRevealState();
}

class _AppRevealState extends State<AppReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _progress;
  bool _started = false;

  Duration get _total => widget.delay + widget.duration;

  Interval get _interval {
    final totalMs = _total.inMilliseconds;
    final rawBegin = totalMs <= 0 ? 0.0 : widget.delay.inMilliseconds / totalMs;
    return Interval(
      rawBegin > 0.99 ? 0.99 : rawBegin,
      1,
      curve: AppCurves.emphasized,
    );
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _total);
    _progress = CurvedAnimation(parent: _controller, curve: _interval);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      if (AppMotion.reduced(context) && _controller.isAnimating) {
        _controller.value = 1;
      }
      return;
    }
    _started = true;
    if (AppMotion.reduced(context) || widget.duration == Duration.zero) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant AppReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.delay == widget.delay &&
        oldWidget.duration == widget.duration) {
      return;
    }
    _controller.duration = _total;
    _progress.curve = _interval;
    if (AppMotion.reduced(context) || widget.duration == Duration.zero) {
      _controller.value = 1;
    } else if (_controller.isAnimating) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _progress,
      child: AnimatedBuilder(
        animation: _progress,
        child: widget.child,
        builder: (context, child) {
          final remaining = 1 - _progress.value;
          final direction = Directionality.of(context) == TextDirection.rtl
              ? -1.0
              : 1.0;
          return Transform.translate(
            offset: Offset(
              widget.slide.dx * remaining * direction,
              widget.slide.dy * remaining,
            ),
            child: child,
          );
        },
      ),
    );
  }
}

class AppStagger extends StatelessWidget {
  const AppStagger({
    super.key,
    required this.children,
    this.axis = Axis.vertical,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.gap = 0,
  });

  final List<Widget> children;
  final Axis axis;
  final CrossAxisAlignment crossAxisAlignment;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Flex(
      direction: axis,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: crossAxisAlignment,
      spacing: gap,
      children: <Widget>[
        for (var index = 0; index < children.length; index++)
          AppReveal(
            delay: AppMotion.staggerDelay(index),
            child: children[index],
          ),
      ],
    );
  }
}

class AppStaggerItem extends StatelessWidget {
  const AppStaggerItem({
    super.key,
    required this.index,
    required this.child,
    this.slide = const Offset(0, 16),
  });

  final int index;
  final Widget child;
  final Offset slide;

  @override
  Widget build(BuildContext context) {
    return AppReveal(
      delay: AppMotion.staggerDelay(index),
      slide: slide,
      child: child,
    );
  }
}
