import 'package:flutter/material.dart';

import 'app_reveal.dart';

class FadeINAnimated extends StatelessWidget {
  const FadeINAnimated({
    super.key,
    required this.delayMilliseconds,
    required this.child,
  });

  final int delayMilliseconds;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppReveal(
      delay: Duration(milliseconds: delayMilliseconds),
      duration: const Duration(milliseconds: 500),
      slide: Offset.zero,
      child: child,
    );
  }
}
