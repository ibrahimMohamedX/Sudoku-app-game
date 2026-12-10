import 'dart:async';

import 'package:flutter/foundation.dart';

import 'auth_session_state.dart';
import 'credential_store.dart';

class SessionManager extends ChangeNotifier {
  SessionManager(this.credentials);

  final CredentialStore credentials;

  final StreamController<AuthSessionState> _controller =
      StreamController<AuthSessionState>.broadcast();

  AuthSessionState _state = const AuthSessionState.unknown();

  AuthSessionState get state => _state;

  Stream<AuthSessionState> get stream => _controller.stream;

  bool get isAuthenticated => _state.isAuthenticated;

  String? get role => _state.role;

  Future<void> restore() async {
    final token = credentials.accessToken;
    if (token == null || token.isEmpty) {
      _setState(const AuthSessionState.unauthenticated());
      return;
    }
    final expiresAt = credentials.expiresAt;
    final refreshToken = credentials.refreshToken;
    final expired = expiresAt != null && !expiresAt.isAfter(DateTime.now());
    final canRefresh = refreshToken != null && refreshToken.isNotEmpty;
    if (expired && !canRefresh) {
      await credentials.clear();
      _setState(const AuthSessionState.unauthenticated());
      return;
    }
    await syncFromStore();
  }

  Future<void> syncFromStore() async {
    final token = credentials.accessToken;
    if (token == null || token.isEmpty) {
      _setState(const AuthSessionState.unauthenticated());
      return;
    }
    _setState(
      AuthSessionState.authenticated(
        accessToken: token,
        expiresAt: credentials.expiresAt,
        role: credentials.role,
      ),
    );
  }

  Future<void> start({
    required String accessToken,
    String? refreshToken,
    DateTime? expiresAt,
    String? role,
  }) async {
    await credentials.clear();
    await credentials.save(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresAt: expiresAt,
      role: role,
    );
    _setState(
      AuthSessionState.authenticated(
        accessToken: accessToken,
        expiresAt: expiresAt,
        role: role,
      ),
    );
  }

  Future<void> setRole(String? role) async {
    await credentials.saveRole(role);
    final current = _state;
    final token = current.accessToken;
    if (!current.isAuthenticated || token == null) {
      return;
    }
    _setState(
      AuthSessionState.authenticated(
        accessToken: token,
        expiresAt: current.expiresAt,
        role: role,
      ),
    );
  }

  Future<void> updateTokens({
    required String accessToken,
    String? refreshToken,
    DateTime? expiresAt,
  }) async {
    await credentials.save(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresAt: expiresAt,
    );
    if (expiresAt == null) {
      await credentials.clearExpiry();
    }
    _setState(
      AuthSessionState.authenticated(
        accessToken: accessToken,
        expiresAt: expiresAt,
        role: credentials.role,
      ),
    );
  }

  Future<void> end() async {
    await credentials.clear();
    _setState(const AuthSessionState.unauthenticated());
  }

  Future<void> expire() async {
    await credentials.clear();
    _setState(const AuthSessionState.unauthenticated());
  }

  void _setState(AuthSessionState next) {
    if (_state == next) {
      return;
    }
    _state = next;
    if (!_controller.isClosed) {
      _controller.add(next);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    if (!_controller.isClosed) {
      _controller.close();
    }
    super.dispose();
  }
}
