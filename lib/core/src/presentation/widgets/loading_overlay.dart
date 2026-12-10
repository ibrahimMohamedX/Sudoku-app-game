import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import 'loading_data.dart';

class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
  });

  final bool isLoading;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final duration = AppMotion.scaled(context, AppDurations.normal);
    return Scaffold(
      body: Stack(
        children: <Widget>[
          child,
          IgnorePointer(
            ignoring: !isLoading,
            child: AnimatedOpacity(
              opacity: isLoading ? 1 : 0,
              duration: duration,
              curve: AppCurves.standard,
              child: Stack(
                children: <Widget>[
                  Positioned.fill(child: ColoredBox(color: palette.scrim)),
                  if (isLoading) const LoadingData(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
