import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../../theme/app_typography.dart';
import '../../theme/app_durations.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_text_styles.dart';

class AppStepper extends StatelessWidget {
  const AppStepper({
    super.key,
    required this.steps,
    required this.current,
    this.dotSize = 28,
  });

  final List<String> steps;
  final int current;
  final double dotSize;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final duration = AppMotion.scaled(context, AppDurations.normal);
    final total = steps.length;
    final position = current < 0 ? 0 : (current >= total ? total - 1 : current);
    final summary = total == 0
        ? ''
        : '${AppLocalizations.of(context).text('app.stepOf', args: <String, Object?>{'current': position + 1, 'total': total})}: ${steps[position]}';
    return Semantics(
      container: true,
      label: summary,
      child: ExcludeSemantics(child: _row(context, palette, duration, total)),
    );
  }

  Widget _row(
    BuildContext context,
    AppPalette palette,
    Duration duration,
    int total,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (var index = 0; index < total; index++) ...<Widget>[
          Expanded(
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: index == 0
                          ? const SizedBox.shrink()
                          : _Connector(
                              active: index <= current,
                              duration: duration,
                            ),
                    ),
                    _Dot(
                      size: dotSize,
                      index: index,
                      done: index < current,
                      active: index == current,
                      duration: duration,
                    ),
                    Expanded(
                      child: index == total - 1
                          ? const SizedBox.shrink()
                          : _Connector(
                              active: index < current,
                              duration: duration,
                            ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  steps[index],
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.labelSmall.copyWith(
                    color: index <= current
                        ? palette.textPrimary
                        : palette.textTertiary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Connector extends StatelessWidget {
  const _Connector({required this.active, required this.duration});

  final bool active;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AnimatedContainer(
      duration: duration,
      curve: AppCurves.standard,
      height: 2,
      color: active ? palette.accent : palette.border,
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({
    required this.size,
    required this.index,
    required this.done,
    required this.active,
    required this.duration,
  });

  final double size;
  final int index;
  final bool done;
  final bool active;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final filled = done || active;
    return Semantics(
      selected: active,
      child: AnimatedContainer(
        duration: duration,
        curve: AppCurves.standard,
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done
              ? palette.accent
              : (active ? palette.primaryContainer : palette.surface),
          border: Border.all(
            color: filled ? palette.accent : palette.inputBorder,
            width: 2,
          ),
        ),
        alignment: Alignment.center,
        child: done
            ? Icon(
                Icons.check_rounded,
                size: size * 0.6,
                color: palette.surface,
              )
            : Text(
                '${index + 1}',
                style: AppTextStyles.tabular(
                  context.textStyles.labelSmall.copyWith(
                    color: active ? palette.accent : palette.textTertiary,
                  ),
                ),
              ),
      ),
    );
  }
}
