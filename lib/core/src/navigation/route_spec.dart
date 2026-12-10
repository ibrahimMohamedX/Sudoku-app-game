import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'core_navigator_key.dart';
import 'role_guard.dart';

sealed class RouteSpec {
  const RouteSpec({this.name});

  final String? name;
}

final class GoRouteSpec extends RouteSpec {
  const GoRouteSpec({
    required this.path,
    required this.builder,
    super.name,
    this.routes = const <RouteSpec>[],
    this.useRootNavigator = false,
    this.redirect,
  });

  final String path;
  final Widget Function(BuildContext context, GoRouterState state) builder;
  final List<RouteSpec> routes;
  final bool useRootNavigator;
  final RouteRedirect? redirect;
}

final class ShellRouteSpec extends RouteSpec {
  const ShellRouteSpec({
    required this.builder,
    required this.routes,
    super.name,
  });

  final Widget Function(BuildContext context, GoRouterState state, Widget child)
  builder;
  final List<RouteSpec> routes;
}

List<RouteBase> convertRoutes(List<RouteSpec> specs) {
  return <RouteBase>[
    for (final spec in specs)
      switch (spec) {
        final GoRouteSpec go => GoRoute(
          path: go.path,
          name: go.name,
          parentNavigatorKey: go.useRootNavigator ? coreNavigatorKey : null,
          builder: go.builder,
          redirect: go.redirect,
          routes: convertRoutes(go.routes),
        ),
        final ShellRouteSpec shell => ShellRoute(
          builder: shell.builder,
          routes: convertRoutes(shell.routes),
        ),
      },
  ];
}
