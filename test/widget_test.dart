import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sudoku/app.dart';
import 'package:sudoku/core/core.dart';

void main() {
  testWidgets('app boots into the login screen', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.runAsync(
      () => DevCore.initialize(
        config: const CoreConfig(
          baseUrl: 'https://example.com/',
          appName: 'Test',
        ),
        initialLocation: '/login',
        loginPath: '/login',
        postLoginPath: '/home',
        routes: <RouteSpec>[
          GoRouteSpec(
            path: '/login',
            builder: (context, state) =>
                const Scaffold(body: Text('login-screen')),
          ),
          GoRouteSpec(
            path: '/home',
            builder: (context, state) =>
                const Scaffold(body: Text('home-screen')),
          ),
        ],
      ),
    );

    await tester.pumpWidget(const App());
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('login-screen'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(DevCore.reset);
  });
}
