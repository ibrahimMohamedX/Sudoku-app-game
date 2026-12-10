import 'package:flutter/material.dart';

import '../../theme/app_motion.dart';

class AppSharedElement extends StatelessWidget {
  const AppSharedElement({
    super.key,
    required this.tag,
    required this.child,
    this.transitionOnUserGestures = true,
  });

  final Object tag;
  final Widget child;
  final bool transitionOnUserGestures;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) {
      return child;
    }
    return Hero(
      tag: tag,
      transitionOnUserGestures: transitionOnUserGestures,
      createRectTween: (begin, end) {
        return MaterialRectCenterArcTween(begin: begin, end: end);
      },
      flightShuttleBuilder:
          (context, animation, direction, fromContext, toContext) {
            final target = direction == HeroFlightDirection.push
                ? toContext.widget
                : fromContext.widget;
            return Material(type: MaterialType.transparency, child: target);
          },
      child: child,
    );
  }
}
