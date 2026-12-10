import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';

import '../../navigation/core_navigator_key.dart';
import 'app_feedback.dart';
import 'snack_bar_feedback.dart';

Future<void> registerFeedbackDependencies(
  GetIt locator, {
  GlobalKey<NavigatorState>? navigatorKey,
}) async {
  if (locator.isRegistered<AppFeedback>()) {
    return;
  }
  locator.registerLazySingleton<AppFeedback>(
    () => SnackBarFeedback(navigatorKey: navigatorKey ?? coreNavigatorKey),
  );
}
