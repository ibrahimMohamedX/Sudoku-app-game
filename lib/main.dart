import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:sudoku/core/core.dart';
import 'app.dart';
import 'config/app_env.dart';
import 'features/profile/profile_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/journey/journey_screen.dart';
import 'features/game/game_module.dart';
import 'features/game/presentation/controller/game_controller.dart';
import 'features/game/presentation/screens/game_screen.dart';
import 'features/home/home_screen.dart';
import 'features/stats/stats_screen.dart';
import 'shared/l10n/game_strings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GameStrings.register();
  await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await DevCore.initialize(
    config: CoreConfig(
      baseUrl: AppEnv.baseUrl,
      appName: AppEnv.appName,
      enableLogging: kDebugMode,
    ),
    initialLocation: '/',
    publicPaths: const <String>{
      '/',
      '/game',
      '/stats',
      '/journey',
      '/profile',
      '/settings',
    },
    modules: <CoreModule>[registerGameDependencies],
    routes: <RouteSpec>[
      GoRouteSpec(path: '/', builder: (context, state) => const HomeScreen()),
      GoRouteSpec(
        path: '/game',
        builder: (context, state) => const GameScreen(),
      ),
      GoRouteSpec(
        path: '/journey',
        builder: (context, state) => const JourneyScreen(),
      ),
      GoRouteSpec(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRouteSpec(
        path: '/stats',
        builder: (context, state) => const StatsScreen(),
      ),
      GoRouteSpec(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
  await DevCore.locator<GameController>().load();
  runApp(const App());
}
