import 'package:flutter/material.dart';

import '../utils/platform_info.dart';

import '../storage/key_value_store.dart';
import '../storage/storage_keys.dart';

class ThemeController extends ChangeNotifier {
  ThemeController({required this.store, ThemeMode mode = ThemeMode.system})
    : _themeMode = mode;

  final KeyValueStore store;
  ThemeMode _themeMode;

  ThemeMode get mode => _themeMode;

  bool get isDark => _themeMode == ThemeMode.dark;

  bool get isEffectivelyDark => switch (_themeMode) {
    ThemeMode.dark => true,
    ThemeMode.light => false,
    ThemeMode.system => PlatformInfo.brightness == Brightness.dark,
  };

  Future<void> load() async {
    final saved = store.readString(StorageKeys.themeMode);
    if (saved == null || saved.isEmpty) {
      return;
    }
    for (final mode in ThemeMode.values) {
      if (mode.name == saved) {
        _themeMode = mode;
        notifyListeners();
        return;
      }
    }
  }

  Future<void> setMode(ThemeMode mode) async {
    if (_themeMode == mode) {
      return;
    }
    _themeMode = mode;
    await store.write(StorageKeys.themeMode, mode.name);
    notifyListeners();
  }

  Future<void> toggle() async {
    await setMode(isEffectivelyDark ? ThemeMode.light : ThemeMode.dark);
  }
}
