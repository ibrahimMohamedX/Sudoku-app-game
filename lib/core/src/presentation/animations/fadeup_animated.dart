import 'package:flutter/material.dart';

import 'app_reveal.dart';

class FadeupAnimated extends StatelessWidget {
  const FadeupAnimated({
    super.key,
    required this.delayMilliseconds,
    required this.widget,
  });

  final int delayMilliseconds;
  final Widget widget;

  @override
  Widget build(BuildContext context) {
    return AppReveal(
      delay: Duration(milliseconds: delayMilliseconds),
      duration: const Duration(milliseconds: 500),
      slide: const Offset(0, 20),
      child: widget,
    );
  }
}
