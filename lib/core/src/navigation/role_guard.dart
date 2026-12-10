import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../auth/session_manager.dart';

typedef RouteRedirect =
    FutureOr<String?> Function(BuildContext context, GoRouterState state);

abstract final class RoleGuard {
  RoleGuard._();

  static RouteRedirect require({
    required SessionManager session,
    required Set<String> roles,
    String fallbackPath = '/',
  }) {
    return (context, state) {
      final role = session.role;
      if (role != null && roles.contains(role)) {
        return null;
      }
      return fallbackPath;
    };
  }
}
