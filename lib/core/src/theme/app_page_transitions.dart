import 'package:flutter/material.dart';

import 'app_durations.dart';
import 'app_motion.dart';

class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  static const double _slideDistance = 0.04;

  @override
  Duration get transitionDuration => AppDurations.page;

  @override
  Duration get reverseTransitionDuration => AppDurations.normal;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (AppMotion.reduced(context)) {
      return child;
    }
    final enter = CurvedAnimation(
      parent: animation,
      curve: AppCurves.emphasized,
      reverseCurve: AppCurves.exit,
    );
    final cover = CurvedAnimation(
      parent: secondaryAnimation,
      curve: AppCurves.standard,
    );
    final slide = Tween<Offset>(
      begin: const Offset(0, _slideDistance),
      end: Offset.zero,
    ).animate(enter);
    final dim = Tween<double>(begin: 1, end: 0.96).animate(cover);
    return FadeTransition(
      opacity: dim,
      child: FadeTransition(
        opacity: enter,
        child: SlideTransition(position: slide, child: child),
      ),
    );
  }
}
