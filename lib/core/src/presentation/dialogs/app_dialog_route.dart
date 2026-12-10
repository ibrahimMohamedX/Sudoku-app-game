import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../animations/status_icon.dart';

Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool useRootNavigator = true,
  Color? barrierColor,
  String? barrierLabel,
  RouteSettings? routeSettings,
}) {
  final label = barrierDismissible
      ? (barrierLabel ??
            MaterialLocalizations.of(context).modalBarrierDismissLabel)
      : null;
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: label,
    barrierColor: barrierColor ?? context.palette.scrim,
    transitionDuration: AppMotion.scaled(context, AppDurations.normal),
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      return SafeArea(
        child: Semantics(
          scopesRoute: true,
          explicitChildNodes: true,
          child: builder(dialogContext),
        ),
      );
    },
    transitionBuilder: (dialogContext, animation, secondaryAnimation, child) {
      final fade = CurvedAnimation(
        parent: animation,
        curve: AppCurves.enter,
        reverseCurve: AppCurves.exit,
      );
      final scale = CurvedAnimation(
        parent: animation,
        curve: AppCurves.springSnappy,
        reverseCurve: AppCurves.exit,
      );
      return FadeTransition(
        opacity: fade,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1).animate(scale),
          child: child,
        ),
      );
    },
  );
}

class AppDialogSurface extends StatelessWidget {
  const AppDialogSurface({
    super.key,
    required this.child,
    this.maxWidth = AppSizes.dialogMaxWidth,
    this.padding = const EdgeInsets.all(AppSpacing.xl),
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final radius = context.shape.dialogRadius;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Material(
            type: MaterialType.transparency,
            child: DecoratedBox(
              key: const Key('app-dialog-surface'),
              decoration: BoxDecoration(
                color: palette.surfaceRaised,
                borderRadius: radius,
                border: Border.all(color: palette.border),
                boxShadow: palette.shadowHigh,
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: Stack(
                  children: <Widget>[
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: <Color>[
                              palette.accent.withValues(alpha: 0.10),
                              palette.accent.withValues(alpha: 0.0),
                            ],
                            stops: const <double>[0, 0.4],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: padding,
                      child: SingleChildScrollView(child: child),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AppDialogLayout extends StatelessWidget {
  const AppDialogLayout({
    super.key,
    required this.title,
    this.message,
    this.status,
    this.icon,
    this.content,
    this.actions = const <Widget>[],
  });

  final String title;
  final String? message;
  final AppStatus? status;
  final IconData? icon;
  final Widget? content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = message;
    final extra = content;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (status != null) ...<Widget>[
          Center(
            child: AnimatedStatusIcon(status: status!, icon: icon),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        Text(
          title,
          textAlign: TextAlign.center,
          style: context.textStyles.headlineSmall.copyWith(
            color: palette.textPrimary,
          ),
        ),
        if (text != null) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Text(
            text,
            textAlign: TextAlign.center,
            style: context.textStyles.bodyMedium.copyWith(
              color: palette.textSecondary,
            ),
          ),
        ],
        if (extra != null) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          extra,
        ],
        if (actions.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.xl),
          if (actions.length <= 2)
            Row(
              children: <Widget>[
                for (
                  var index = 0;
                  index < actions.length;
                  index++
                ) ...<Widget>[
                  if (index > 0) const SizedBox(width: AppSpacing.md),
                  Expanded(child: actions[index]),
                ],
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (
                  var index = 0;
                  index < actions.length;
                  index++
                ) ...<Widget>[
                  if (index > 0) const SizedBox(height: AppSpacing.md),
                  actions[index],
                ],
              ],
            ),
        ],
      ],
    );
  }
}
