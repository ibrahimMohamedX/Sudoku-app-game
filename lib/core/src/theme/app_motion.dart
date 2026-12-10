import 'package:flutter/material.dart';

import 'app_durations.dart';
import 'app_spring.dart';

abstract final class AppCurves {
  static const Curve standard = Curves.easeInOutCubic;

  static const Curve enter = Curves.easeOutCubic;

  static const Curve exit = Curves.easeInCubic;

  static const Curve emphasized = Cubic(0.05, 0.7, 0.1, 1.0);

  static const Curve spring = AppSpringCurve();

  static const Curve springSnappy = AppSpringCurve(
    damping: 0.82,
    frequency: 15,
  );

  static const Curve springBouncy = AppSpringCurve(damping: 0.6, frequency: 12);
}

abstract final class AppMotion {
  static const double pressedScale = 0.97;

  static const int maxStaggerItems = 8;

  static const double sharedAxisOffset = 0.06;

  static const double fadeThroughScale = 0.96;

  static bool reduced(BuildContext context) {
    return MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  static Duration scaled(BuildContext context, Duration duration) {
    return reduced(context) ? Duration.zero : duration;
  }

  static Duration staggerDelay(int index) {
    final capped = index < maxStaggerItems ? index : maxStaggerItems;
    return AppDurations.stagger * capped;
  }
}
