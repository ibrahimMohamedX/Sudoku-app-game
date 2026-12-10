import 'package:flutter/material.dart';

import '../localization/app_localizations.dart';
import '../localization/locale_controller.dart';
import '../theme/app_design.dart';
import '../theme/theme_controller.dart';
import 'dev_core.dart';

class DevCoreBuilder extends StatelessWidget {
  const DevCoreBuilder({super.key, required this.builder});

  final Widget Function(
    BuildContext context,
    ThemeMode themeMode,
    Locale? locale,
  )
  builder;

  @override
  Widget build(BuildContext context) {
    if (!DevCore.isUiReady) {
      throw StateError(
        'DevCore.initialize or DevCore.initializeUi must run before '
        'DevCoreBuilder.',
      );
    }
    final theme = DevCore.locator<ThemeController>();
    final locales = DevCore.locator<LocaleController>();
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[theme, locales]),
      builder: (context, _) => builder(context, theme.mode, locales.locale),
    );
  }
}

class DevCoreApp extends StatelessWidget {
  const DevCoreApp({
    super.key,
    this.design = const AppDesign(),
    this.title = '',
    this.builder,
    this.extraDelegates = const <LocalizationsDelegate<dynamic>>[],
    this.supportedLocales,
    this.scaffoldMessengerKey,
    this.debugShowCheckedModeBanner = false,
  });

  final AppDesign design;
  final String title;
  final TransitionBuilder? builder;
  final List<LocalizationsDelegate<dynamic>> extraDelegates;
  final List<Locale>? supportedLocales;
  final GlobalKey<ScaffoldMessengerState>? scaffoldMessengerKey;
  final bool debugShowCheckedModeBanner;

  @override
  Widget build(BuildContext context) {
    return DevCoreBuilder(
      builder: (context, mode, locale) {
        final typographyLocale =
            locale ?? WidgetsBinding.instance.platformDispatcher.locale;
        return MaterialApp.router(
          title: title,
          debugShowCheckedModeBanner: debugShowCheckedModeBanner,
          routerConfig: DevCore.router.router,
          theme: design.light(locale: typographyLocale),
          darkTheme: design.dark(locale: typographyLocale),
          themeMode: mode,
          locale: locale,
          supportedLocales:
              supportedLocales ?? AppLocalizations.supportedLocales,
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            ...extraDelegates,
            ...AppLocalizations.delegates,
          ],
          scaffoldMessengerKey: scaffoldMessengerKey,
          builder: builder,
        );
      },
    );
  }
}
