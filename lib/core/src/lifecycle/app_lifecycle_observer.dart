import 'dart:async';

import 'package:flutter/widgets.dart';

class AppLifecycleObserver extends WidgetsBindingObserver {
  AppLifecycleObserver({
    this.onDetached,
    this.onResumed,
    this.onPaused,
    this.onInactive,
    this.onHidden,
  });

  final Future<void> Function()? onDetached;
  final Future<void> Function()? onResumed;
  final Future<void> Function()? onPaused;
  final Future<void> Function()? onInactive;
  final Future<void> Function()? onHidden;

  bool _attached = false;

  void attach() {
    if (_attached) {
      return;
    }
    _attached = true;
    WidgetsBinding.instance.addObserver(this);
  }

  void detach() {
    if (!_attached) {
      return;
    }
    _attached = false;
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.detached:
        unawaited(_invoke(onDetached));
      case AppLifecycleState.resumed:
        unawaited(_invoke(onResumed));
      case AppLifecycleState.inactive:
        unawaited(_invoke(onInactive));
      case AppLifecycleState.paused:
        unawaited(_invoke(onPaused));
      case AppLifecycleState.hidden:
        unawaited(_invoke(onHidden));
    }
  }

  Future<void> _invoke(Future<void> Function()? callback) async {
    final handler = callback;
    if (handler != null) {
      await handler();
    }
  }
}
