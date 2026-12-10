import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../auth/auth_session_state.dart';
import '../auth/session_manager.dart';

class AuthRedirectGuard {
  AuthRedirectGuard({
    required this.session,
    required this.loginPath,
    this.postLoginPath,
    this.publicPaths = const <String>{},
    this.roleHomePaths = const <String, String>{},
    this.preserveRequestedLocation = true,
  });

  static const String notFoundPath = '/not-found';
  static const String returnToParam = 'from';

  final SessionManager session;
  final String loginPath;
  final String? postLoginPath;
  final Set<String> publicPaths;
  final Map<String, String> roleHomePaths;
  final bool preserveRequestedLocation;

  FutureOr<String?> call(BuildContext context, GoRouterState state) {
    return evaluate(
      status: session.state.status,
      location: state.matchedLocation,
      requestedLocation: state.uri.toString(),
      returnTo: state.uri.queryParameters[returnToParam],
      role: session.role,
    );
  }

  String? evaluate({
    required AuthStatus status,
    required String location,
    String? requestedLocation,
    String? returnTo,
    String? role,
  }) {
    if (location == notFoundPath) {
      return null;
    }
    if (location == loginPath) {
      if (status != AuthStatus.authenticated) {
        return null;
      }
      final target =
          _safeReturnTo(returnTo) ?? roleHomePaths[role] ?? postLoginPath;
      return target == null || target == location ? null : target;
    }
    if (publicPaths.contains(location)) {
      return null;
    }
    if (status == AuthStatus.unauthenticated) {
      final requested = requestedLocation;
      if (!preserveRequestedLocation ||
          requested == null ||
          requested.isEmpty ||
          requested == '/') {
        return loginPath;
      }
      return Uri(
        path: loginPath,
        queryParameters: <String, String>{returnToParam: requested},
      ).toString();
    }
    return null;
  }

  String? _safeReturnTo(String? value) {
    if (!preserveRequestedLocation || value == null || value.isEmpty) {
      return null;
    }
    if (!value.startsWith('/') || value.startsWith('//')) {
      return null;
    }
    final path = Uri.tryParse(value)?.path;
    if (path == null || path == loginPath || path == notFoundPath) {
      return null;
    }
    return value;
  }
}
