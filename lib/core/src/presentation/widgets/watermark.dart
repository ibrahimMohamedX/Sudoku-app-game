import 'package:flutter/material.dart';

import '../../responsive/responsive.dart';
import '../../theme/theme.dart';

class WaterMark extends StatelessWidget {
  const WaterMark({super.key, this.text});

  final String? text;

  @override
  Widget build(BuildContext context) {
    final label = text;
    if (label == null || label.isEmpty) {
      return const SizedBox.shrink();
    }
    final style = Responsive.isDesktop(context)
        ? context.textStyles.bodyMedium
        : context.textStyles.bodySmall;
    return Align(
      alignment: Alignment.center,
      child: Text(
        label,
        style: style.copyWith(color: context.palette.textTertiary),
      ),
    );
  }
}
