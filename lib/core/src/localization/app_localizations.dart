import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'translations.dart';

class AppLocalizations {
  const AppLocalizations(this.locale);

  final Locale locale;

  static const List<Locale> builtInLocales = <Locale>[
    Locale('en'),
    Locale('ar'),
  ];

  static List<Locale> get supportedLocales {
    final codes = <String>{
      ...builtInLocales.map((locale) => locale.languageCode),
      ..._extensions.keys,
    };
    return <Locale>[for (final code in codes) Locale(code)];
  }

  static const Locale fallbackLocale = Locale('en');

  static final Map<String, Map<String, String>> _extensions =
      <String, Map<String, String>>{};

  static void extend(String languageCode, Map<String, String> entries) {
    _extensions
        .putIfAbsent(languageCode, () => <String, String>{})
        .addAll(entries);
  }

  static void registerModule(TranslationModule module) {
    module.entries.forEach(extend);
  }

  static void clearExtensions() {
    _extensions.clear();
  }

  static const Set<String> _rtlLanguages = <String>{'ar', 'he', 'fa', 'ur'};

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<LocalizationsDelegate<dynamic>> delegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ];

  static AppLocalizations of(BuildContext context) {
    return maybeOf(context) ?? const AppLocalizations(fallbackLocale);
  }

  static AppLocalizations? maybeOf(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  bool get isRtl => _rtlLanguages.contains(locale.languageCode);

  TextDirection get direction => isRtl ? TextDirection.rtl : TextDirection.ltr;

  String? _lookup(String key) {
    return _extensions[locale.languageCode]?[key] ??
        translations[locale.languageCode]?[key] ??
        _extensions['en']?[key] ??
        translations['en']?[key];
  }

  bool has(String key) => _lookup(key) != null;

  String text(String key, {Map<String, Object?>? args}) {
    var value = _lookup(key) ?? key;
    if (args == null || args.isEmpty) {
      return value;
    }
    for (final entry in args.entries) {
      value = value.replaceAll('{${entry.key}}', '${entry.value}');
    }
    return value;
  }

  String plural(String key, int count, {Map<String, Object?>? args}) {
    final form = switch (count) {
      0 => 'zero',
      1 => 'one',
      2 => 'two',
      _ => 'other',
    };
    final merged = <String, Object?>{'count': count, ...?args};
    for (final candidate in <String>['$key.$form', '$key.other', key]) {
      if (has(candidate)) {
        return text(candidate, args: merged);
      }
    }
    return text(key, args: merged);
  }
}

@immutable
class TranslationModule {
  const TranslationModule({required this.name, required this.entries});

  final String name;
  final Map<String, Map<String, String>> entries;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => AppLocalizations.supportedLocales.any(
    (Locale supported) => supported.languageCode == locale.languageCode,
  );

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) {
    return false;
  }
}

extension CoreLocalization on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  String tr(String key, {Map<String, Object?>? args}) =>
      l10n.text(key, args: args);

  bool get isRtl => l10n.isRtl;

  TextDirection get direction => l10n.direction;
}
