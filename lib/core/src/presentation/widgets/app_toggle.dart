import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../animations/app_interactive.dart';

class AppSwitch extends StatelessWidget {
  const AppSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.focusNode,
    this.tapTarget = true,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool tapTarget;

  static const double _width = 52;
  static const double _height = 30;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final duration = AppMotion.scaled(context, AppDurations.normal);
    final enabled = onChanged != null;
    return Semantics(
      toggled: value,
      enabled: enabled,
      label: semanticLabel,
      excludeSemantics: true,
      onTap: enabled ? () => onChanged!(!value) : null,
      child: AppInteractive(
        enabled: enabled,
        focusNode: focusNode,
        isButton: false,
        pressedScale: 1,
        minTapSize: tapTarget
            ? const Size(AppSizes.minTapTarget, AppSizes.minTapTarget)
            : null,
        haptic: AppHaptic.selection,
        onTap: enabled ? () => onChanged!(!value) : null,
        builder: (context, state) {
          final Color track;
          final Color thumb;
          if (!enabled) {
            track = palette.surfaceSunken;
            thumb = palette.borderStrong;
          } else if (value) {
            track = palette.primary;
            thumb = palette.onPrimary;
          } else {
            track = state.hovered
                ? palette.borderStrong
                : palette.surfaceSunken;
            thumb = palette.textTertiary;
          }
          final diameter = value ? 24.0 : 18.0;
          final thumbWidth = state.pressed ? diameter + 6 : diameter;
          return AnimatedContainer(
            duration: duration,
            curve: AppCurves.springSnappy,
            width: _width,
            height: _height,
            padding: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: track,
              borderRadius: context.shape.pillRadius,
              border: Border.all(
                color: value ? Colors.transparent : palette.inputBorder,
                width: 1.5,
              ),
              gradient: value && enabled ? context.effects.brandGradient : null,
              boxShadow: <BoxShadow>[
                if (value && enabled)
                  ...context.effects.glowShadows(
                    palette.primary,
                    intensity: 0.6,
                  ),
                if (state.focused) ...context.effects.focusRing,
              ],
            ),
            child: AnimatedAlign(
              duration: duration,
              curve: AppCurves.springSnappy,
              alignment: value
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              child: AnimatedContainer(
                duration: duration,
                curve: AppCurves.springSnappy,
                width: thumbWidth,
                height: diameter,
                decoration: BoxDecoration(
                  color: thumb,
                  borderRadius: BorderRadius.circular(diameter),
                  boxShadow: palette.shadowLow,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class AppCheckbox extends StatelessWidget {
  const AppCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.focusNode,
    this.size = 22,
    this.tapTarget = true,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final double size;
  final bool tapTarget;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final duration = AppMotion.scaled(context, AppDurations.fast);
    final enabled = onChanged != null;
    return Semantics(
      checked: value,
      enabled: enabled,
      label: semanticLabel,
      excludeSemantics: true,
      onTap: enabled ? () => onChanged!(!value) : null,
      child: AppInteractive(
        enabled: enabled,
        focusNode: focusNode,
        isButton: false,
        pressedScale: 0.9,
        minTapSize: tapTarget
            ? const Size(AppSizes.minTapTarget, AppSizes.minTapTarget)
            : null,
        haptic: AppHaptic.selection,
        onTap: enabled ? () => onChanged!(!value) : null,
        builder: (context, state) {
          final Color fill = !enabled
              ? palette.surfaceSunken
              : (value ? palette.primary : Colors.transparent);
          final Color edge = !enabled
              ? palette.border
              : (value
                    ? palette.primary
                    : (state.hovered ? palette.accent : palette.inputBorder));
          return AnimatedContainer(
            duration: duration,
            curve: AppCurves.standard,
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: fill,
              gradient: value && enabled ? context.effects.brandGradient : null,
              borderRadius: context.shape.checkRadius,
              border: Border.all(color: edge, width: 1.8),
              boxShadow: <BoxShadow>[
                if (value && enabled)
                  ...context.effects.glowShadows(
                    palette.primary,
                    intensity: 0.5,
                  ),
                if (state.focused) ...context.effects.focusRing,
              ],
            ),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: value ? 1 : 0),
              duration: AppMotion.scaled(context, AppDurations.normal),
              curve: AppCurves.emphasized,
              builder: (context, progress, child) {
                return CustomPaint(
                  painter: _CheckPainter(
                    progress: progress,
                    color: palette.onPrimary,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  const _CheckPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) {
      return;
    }
    final path = Path()
      ..moveTo(size.width * 0.25, size.height * 0.53)
      ..lineTo(size.width * 0.43, size.height * 0.70)
      ..lineTo(size.width * 0.76, size.height * 0.32);
    final metric = path.computeMetrics().first;
    final visible = metric.extractPath(
      0,
      metric.length * progress.clamp(0.0, 1.0).toDouble(),
    );
    canvas.drawPath(
      visible,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.12
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _CheckPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
