import 'dart:ui' show Brightness, Locale, PlatformDispatcher;

import 'package:flutter/widgets.dart';

abstract final class PlatformInfo {
  PlatformInfo._();

  static PlatformDispatcher get dispatcher {
    try {
      return WidgetsBinding.instance.platformDispatcher;
    } catch (_) {
      return PlatformDispatcher.instance;
    }
  }

  static Locale get locale => dispatcher.locale;

  static Brightness get brightness => dispatcher.platformBrightness;
}
