import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_effects.dart';
import '../../theme/app_typography.dart';
import '../../theme/app_shape.dart';
import '../../theme/app_durations.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_text_styles.dart';

class AppLinearProgress extends StatelessWidget {
  const AppLinearProgress({
    super.key,
    this.value,
    this.height = 8,
    this.status,
    this.semanticLabel,
  });

  final double? value;
  final double height;
  final AppStatus? status;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final effects = context.effects;
    final fillColors = switch (status) {
      null => effects.heroGradient.colors,
      AppStatus.success => effects.successGradient.colors,
      AppStatus.warning => effects.warningGradient.colors,
      AppStatus.danger => effects.dangerGradient.colors,
      AppStatus.info => effects.infoGradient.colors,
    };
    final color = status == null
        ? palette.accent
        : palette.status(status!).main;
    final radius = context.shape.pillRadius;
    final current = value;
    final Widget bar;
    if (current == null) {
      bar = ClipRRect(
        borderRadius: radius,
        child: LinearProgressIndicator(
          minHeight: height,
          color: color,
          backgroundColor: palette.skeletonBase,
        ),
      );
    } else {
      final target = current.clamp(0.0, 1.0).toDouble();
      bar = TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: target),
        duration: AppMotion.scaled(context, AppDurations.slow),
        curve: AppCurves.standard,
        builder: (context, animated, child) {
          return ClipRRect(
            borderRadius: radius,
            child: SizedBox(
              height: height,
              child: Stack(
                children: <Widget>[
                  Positioned.fill(
                    child: ColoredBox(color: palette.skeletonBase),
                  ),
                  PositionedDirectional(
                    start: 0,
                    top: 0,
                    bottom: 0,
                    child: FractionallySizedBox(
                      widthFactor: animated,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: AlignmentDirectional.centerStart,
                            end: AlignmentDirectional.centerEnd,
                            colors: fillColors,
                          ),
                          borderRadius: radius,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }
    return Semantics(
      label: semanticLabel,
      value: current == null ? null : '${(current * 100).round()}%',
      child: bar,
    );
  }
}

class AppCircularProgress extends StatelessWidget {
  const AppCircularProgress({
    super.key,
    required this.value,
    this.size = 72,
    this.strokeWidth = 7,
    this.status,
    this.child,
    this.showPercentage = false,
    this.semanticLabel,
  });

  final double value;
  final double size;
  final double strokeWidth;
  final AppStatus? status;
  final Widget? child;
  final bool showPercentage;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final effects = context.effects;
    final colors = switch (status) {
      null => effects.heroGradient.colors,
      AppStatus.success => effects.successGradient.colors,
      AppStatus.warning => effects.warningGradient.colors,
      AppStatus.danger => effects.dangerGradient.colors,
      AppStatus.info => effects.infoGradient.colors,
    };
    final target = value.clamp(0.0, 1.0).toDouble();
    return Semantics(
      label: semanticLabel,
      value: '${(target * 100).round()}%',
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: target),
        duration: AppMotion.scaled(context, AppDurations.slower),
        curve: AppCurves.standard,
        builder: (context, animated, _) {
          return SizedBox(
            width: size,
            height: size,
            child: CustomPaint(
              painter: _RingPainter(
                progress: animated,
                colors: colors,
                track: palette.skeletonBase,
                strokeWidth: strokeWidth,
              ),
              child: Center(
                child:
                    child ??
                    (showPercentage
                        ? Text(
                            '${(animated * 100).round()}%',
                            style: AppTextStyles.tabular(
                              context.textStyles.labelLarge.copyWith(
                                color: palette.textPrimary,
                              ),
                            ),
                          )
                        : null),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.colors,
    required this.track,
    required this.strokeWidth,
  });

  final double progress;
  final List<Color> colors;
  final Color track;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect =
        Offset(strokeWidth / 2, strokeWidth / 2) &
        Size(size.width - strokeWidth, size.height - strokeWidth);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = track;
    canvas.drawArc(rect, 0, math.pi * 2, false, base);
    if (progress <= 0) {
      return;
    }
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: math.max(math.pi * 2 * progress, 0.01),
        colors: colors,
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(Offset.zero & size);
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * progress, false, arc);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        !identical(oldDelegate.colors, colors) ||
        oldDelegate.track != track ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

class AppSpinner extends StatelessWidget {
  const AppSpinner({super.key, required this.color, this.size = 22});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: AppMotion.scaled(context, AppDurations.fast),
      curve: AppCurves.enter,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.scale(scale: 0.6 + 0.4 * value, child: child),
        );
      },
      child: SizedBox(
        width: size,
        height: size,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          strokeCap: StrokeCap.round,
          color: color,
        ),
      ),
    );
  }
}
