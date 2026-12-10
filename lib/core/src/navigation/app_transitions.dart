import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_durations.dart';
import '../theme/app_motion.dart';

enum AppTransitionType { fade, fadeThrough, sharedAxisX, sharedAxisY, slideUp }

Widget buildAppTransition(
  AppTransitionType type,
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
  switch (type) {
    case AppTransitionType.fade:
      return FadeTransition(opacity: enter, child: child);
    case AppTransitionType.fadeThrough:
      final fadeIn = CurvedAnimation(
        parent: animation,
        curve: const Interval(0.3, 1, curve: AppCurves.enter),
      );
      final fadeOut = CurvedAnimation(
        parent: secondaryAnimation,
        curve: const Interval(0, 0.3, curve: AppCurves.exit),
      );
      return FadeTransition(
        opacity: Tween<double>(begin: 1, end: 0).animate(fadeOut),
        child: FadeTransition(
          opacity: fadeIn,
          child: ScaleTransition(
            scale: Tween<double>(
              begin: AppMotion.fadeThroughScale,
              end: 1,
            ).animate(fadeIn),
            child: child,
          ),
        ),
      );
    case AppTransitionType.sharedAxisX:
      final sign = Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0;
      final offset = AppMotion.sharedAxisOffset * sign;
      final cover = CurvedAnimation(
        parent: secondaryAnimation,
        curve: AppCurves.standard,
      );
      return FadeTransition(
        opacity: Tween<double>(begin: 1, end: 0).animate(cover),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: Offset.zero,
            end: Offset(-offset, 0),
          ).animate(cover),
          child: FadeTransition(
            opacity: enter,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: Offset(offset, 0),
                end: Offset.zero,
              ).animate(enter),
              child: child,
            ),
          ),
        ),
      );
    case AppTransitionType.sharedAxisY:
      final cover = CurvedAnimation(
        parent: secondaryAnimation,
        curve: AppCurves.standard,
      );
      return FadeTransition(
        opacity: Tween<double>(begin: 1, end: 0).animate(cover),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: Offset.zero,
            end: const Offset(0, -AppMotion.sharedAxisOffset),
          ).animate(cover),
          child: FadeTransition(
            opacity: enter,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, AppMotion.sharedAxisOffset),
                end: Offset.zero,
              ).animate(enter),
              child: child,
            ),
          ),
        ),
      );
    case AppTransitionType.slideUp:
      return FadeTransition(
        opacity: enter,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.12),
            end: Offset.zero,
          ).animate(enter),
          child: child,
        ),
      );
  }
}

CustomTransitionPage<T> appTransitionPage<T>({
  required LocalKey key,
  required Widget child,
  AppTransitionType type = AppTransitionType.fadeThrough,
  String? name,
  Object? arguments,
  String? restorationId,
}) {
  return CustomTransitionPage<T>(
    key: key,
    name: name,
    arguments: arguments,
    restorationId: restorationId,
    child: child,
    transitionDuration: AppDurations.page,
    reverseTransitionDuration: AppDurations.normal,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return buildAppTransition(
        type,
        context,
        animation,
        secondaryAnimation,
        child,
      );
    },
  );
}

class AppPageRoute<T> extends PageRouteBuilder<T> {
  AppPageRoute({
    required WidgetBuilder builder,
    AppTransitionType type = AppTransitionType.sharedAxisX,
    super.settings,
    super.fullscreenDialog,
  }) : super(
         transitionDuration: AppDurations.page,
         reverseTransitionDuration: AppDurations.normal,
         pageBuilder: (context, animation, secondaryAnimation) {
           return builder(context);
         },
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           return buildAppTransition(
             type,
             context,
             animation,
             secondaryAnimation,
             child,
           );
         },
       );
}
