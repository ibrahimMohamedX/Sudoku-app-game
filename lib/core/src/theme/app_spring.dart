import 'dart:math' as math;

import 'package:flutter/animation.dart';

class AppSpringCurve extends Curve {
  const AppSpringCurve({this.damping = 0.74, this.frequency = 11})
    : assert(damping > 0 && damping < 1),
      assert(frequency > 0);

  final double damping;
  final double frequency;

  @override
  double transformInternal(double t) {
    final root = math.sqrt(1 - damping * damping);
    final decay = math.exp(-damping * frequency * t);
    final angle = frequency * root * t;
    return 1 - decay * (math.cos(angle) + (damping / root) * math.sin(angle));
  }
}

abstract final class AppSprings {
  static final SpringDescription press = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 700,
    ratio: 0.82,
  );

  static final SpringDescription toggle = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 420,
    ratio: 0.72,
  );

  static final SpringDescription gentle = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 220,
    ratio: 0.86,
  );
}
