import 'package:flutter/material.dart';

import '../../theme/theme.dart';

Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String? title,
  bool isScrollControlled = true,
  bool useSafeArea = true,
  bool isDismissible = true,
  bool enableDrag = true,
  bool useRootNavigator = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: useSafeArea,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    useRootNavigator: useRootNavigator,
    sheetAnimationStyle: AnimationStyle(
      duration: AppMotion.scaled(context, AppDurations.page),
      reverseDuration: AppMotion.scaled(context, AppDurations.normal),
      curve: AppCurves.emphasized,
      reverseCurve: AppCurves.exit,
    ),
    builder: (sheetContext) {
      final content = builder(sheetContext);
      final heading = title;
      if (heading == null) {
        return content;
      }
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              0,
              AppSpacing.xl,
              AppSpacing.md,
            ),
            child: Text(
              heading,
              style: context.textStyles.headlineSmall.copyWith(
                color: sheetContext.palette.textPrimary,
              ),
            ),
          ),
          Flexible(child: content),
        ],
      );
    },
  );
}
