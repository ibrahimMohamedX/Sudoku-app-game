import 'package:flutter/widgets.dart';

import '../utils/platform_info.dart';

import '../storage/key_value_store.dart';
import '../storage/storage_keys.dart';
import 'app_localizations.dart';

class LocaleController extends ChangeNotifier {
  LocaleController({
    required this.store,
    Locale? locale,
    this.followDeviceLocale = true,
  }) : _chosenLocale = locale;

  final KeyValueStore store;
  final bool followDeviceLocale;
  Locale? _chosenLocale;

  Locale get locale => _chosenLocale ?? _deviceOrFallback();

  bool get isRtl => AppLocalizations(locale).isRtl;

  Locale _deviceOrFallback() {
    if (!followDeviceLocale) {
      return AppLocalizations.fallbackLocale;
    }
    final device = PlatformInfo.locale;
    for (final supported in AppLocalizations.supportedLocales) {
      if (supported.languageCode == device.languageCode) {
        return supported;
      }
    }
    return AppLocalizations.fallbackLocale;
  }

  List<Locale> get supportedLocales => AppLocalizations.supportedLocales;

  Future<void> load() async {
    final saved = store.readString(StorageKeys.locale);
    if (saved == null || saved.isEmpty) {
      return;
    }
    for (final supported in AppLocalizations.supportedLocales) {
      if (supported.languageCode == saved) {
        if (_chosenLocale != supported) {
          _chosenLocale = supported;
          notifyListeners();
        }
        return;
      }
    }
  }

  Future<void> setLocale(Locale locale) async {
    final isSupported = AppLocalizations.supportedLocales.any(
      (supported) => supported.languageCode == locale.languageCode,
    );
    if (!isSupported) {
      return;
    }
    if (_chosenLocale == locale) {
      return;
    }
    _chosenLocale = locale;
    await store.write(StorageKeys.locale, locale.languageCode);
    notifyListeners();
  }
}
