import 'package:flutter/foundation.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

@immutable
class AuthSessionState {
  const AuthSessionState._({
    required this.status,
    this.accessToken,
    this.expiresAt,
    this.role,
  });

  const AuthSessionState.unknown() : this._(status: AuthStatus.unknown);

  const AuthSessionState.authenticated({
    required String accessToken,
    DateTime? expiresAt,
    String? role,
  }) : this._(
         status: AuthStatus.authenticated,
         accessToken: accessToken,
         expiresAt: expiresAt,
         role: role,
       );

  const AuthSessionState.unauthenticated()
    : this._(status: AuthStatus.unauthenticated);

  final AuthStatus status;
  final String? accessToken;
  final DateTime? expiresAt;
  final String? role;

  bool get isAuthenticated => status == AuthStatus.authenticated;

  bool get isExpired {
    final expiry = expiresAt;
    return expiry != null && DateTime.now().isAfter(expiry);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthSessionState &&
          other.status == status &&
          other.accessToken == accessToken &&
          other.expiresAt == expiresAt &&
          other.role == role;

  @override
  int get hashCode => Object.hash(status, accessToken, expiresAt, role);

  @override
  String toString() =>
      'AuthSessionState(${status.name}, token: ${accessToken == null ? 'none' : 'set'}, expiresAt: $expiresAt, role: $role)';
}
