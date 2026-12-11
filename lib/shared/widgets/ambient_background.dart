import 'package:flutter/material.dart';

import '../theme/sudoku_palette.dart';

class AmbientBackground extends StatelessWidget {
  const AmbientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(gradient: palette.backgroundGradient),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Positioned(
            top: -140,
            left: -120,
            child: _Orb(
              size: 360,
              color: palette.accent.withValues(
                alpha: palette.isDark ? 0.16 : 0.12,
              ),
            ),
          ),
          Positioned(
            bottom: -170,
            right: -140,
            child: _Orb(
              size: 420,
              color: palette.saffron.withValues(
                alpha: palette.isDark ? 0.11 : 0.14,
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: <Color>[color, color.withValues(alpha: 0)],
            ),
          ),
        ),
      ),
    );
  }
}
