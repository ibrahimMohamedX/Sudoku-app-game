import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'core_navigator_key.dart';
import 'core_pages.dart';
import 'route_spec.dart';

class CoreRouter {
  CoreRouter({
    required this.routes,
    required this.initialLocation,
    this.refreshListenable,
    this.redirect,
    this.observers = const <NavigatorObserver>[],
  }) : _router = _buildRouter(
         routes: routes,
         initialLocation: initialLocation,
         refreshListenable: refreshListenable,
         redirect: redirect,
         observers: observers,
       );

  final List<RouteSpec> routes;
  final String initialLocation;
  final Listenable? refreshListenable;
  final FutureOr<String?> Function(BuildContext, GoRouterState)? redirect;
  final List<NavigatorObserver> observers;

  final GoRouter _router;

  GoRouter get router => _router;

  static GoRouter _buildRouter({
    required List<RouteSpec> routes,
    required String initialLocation,
    required Listenable? refreshListenable,
    required FutureOr<String?> Function(BuildContext, GoRouterState)? redirect,
    required List<NavigatorObserver> observers,
  }) {
    return GoRouter(
      navigatorKey: coreNavigatorKey,
      initialLocation: initialLocation,
      routes: convertRoutes(routes),
      redirect: redirect,
      refreshListenable: refreshListenable,
      observers: observers,
      errorBuilder: (context, state) =>
          NotFoundPage(homeLocation: initialLocation),
    );
  }

  void dispose() {
    _router.dispose();
  }
}
