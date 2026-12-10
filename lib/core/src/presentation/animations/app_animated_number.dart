import 'package:flutter/material.dart';

import '../../theme/app_durations.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text_styles.dart';

class AppAnimatedNumber extends StatelessWidget {
  const AppAnimatedNumber({
    super.key,
    required this.value,
    this.formatter,
    this.style,
    this.duration,
    this.textAlign,
  });

  final double value;
  final String Function(double value)? formatter;
  final TextStyle? style;
  final Duration? duration;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final base = AppTextStyles.tabular(
      style ?? DefaultTextStyle.of(context).style,
    );
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value),
      duration: AppMotion.scaled(context, duration ?? AppDurations.slower),
      curve: AppCurves.enter,
      builder: (context, current, child) {
        final text = formatter?.call(current) ?? current.round().toString();
        return Text(text, style: base, textAlign: textAlign);
      },
    );
  }
}
