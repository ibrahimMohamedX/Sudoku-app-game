import 'package:flutter/material.dart';

import '../theme/sudoku_palette.dart';

class LogoMark extends StatefulWidget {
  const LogoMark({super.key, this.size = 84});

  final double size;

  @override
  State<LogoMark> createState() => _LogoMarkState();
}

class _LogoMarkState extends State<LogoMark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    return CustomPaint(
      size: Size.square(widget.size),
      painter: _LogoPainter(progress: _controller, palette: palette),
    );
  }
}

class _LogoPainter extends CustomPainter {
  _LogoPainter({required this.progress, required this.palette})
    : super(repaint: progress);

  final Animation<double> progress;
  final SudokuPalette palette;

  static const List<int> _filled = <int>[0, 2, 4, 6, 8];

  @override
  void paint(Canvas canvas, Size size) {
    final frame = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.width * 0.26),
    );
    canvas.drawRRect(
      frame.shift(Offset(0, size.height * 0.06)),
      Paint()..color = palette.shadow,
    );
    canvas.drawRRect(
      frame,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            palette.accent,
            Color.lerp(palette.accent, palette.saffron, 0.45) ?? palette.accent,
          ],
        ).createShader(Offset.zero & size),
    );
    final pad = size.width * 0.17;
    final cell = (size.width - pad * 2) / 3;
    final gap = cell * 0.12;
    for (var index = 0; index < 9; index++) {
      final start = index * 0.07;
      final local = ((progress.value - start) / 0.4).clamp(0.0, 1.0);
      final eased = Curves.easeOutBack.transform(local);
      final row = index ~/ 3;
      final col = index % 3;
      final rect = Rect.fromLTWH(
        pad + col * cell + gap / 2,
        pad + row * cell + gap / 2,
        cell - gap,
        cell - gap,
      );
      final scaled = Rect.fromCenter(
        center: rect.center,
        width: rect.width * eased,
        height: rect.height * eased,
      );
      final filled = _filled.contains(index);
      canvas.drawRRect(
        RRect.fromRectAndRadius(scaled, Radius.circular(cell * 0.22)),
        Paint()
          ..color = filled
              ? palette.onAccent.withValues(alpha: 0.95)
              : palette.onAccent.withValues(alpha: 0.28),
      );
    }
  }

  @override
  bool shouldRepaint(_LogoPainter old) => old.palette != palette;
}
