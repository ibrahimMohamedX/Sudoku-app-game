import 'package:flutter/material.dart';
import 'package:sudoku/core/core.dart';

import '../../shared/settings/play_mode.dart';
import '../../shared/theme/brand.dart';
import '../../shared/theme/sudoku_palette.dart';
import '../../shared/widgets/pill_button.dart';

/// The very first question: how much teaching does the player want? The
/// answer is stored and can be changed later in Settings.
Future<PlayMode?> showPlayModeAsk(BuildContext context) {
  return showDialog<PlayMode>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) => const PlayModeAsk(),
  );
}

class PlayModeAsk extends StatefulWidget {
  const PlayModeAsk({super.key});

  @override
  State<PlayModeAsk> createState() => _PlayModeAskState();
}

class _PlayModeAskState extends State<PlayModeAsk> {
  PlayMode _choice = PlayMode.both;

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(BrandShape.rLg),
            border: Border.all(color: Brand.hairlineFor(palette.isDark)),
            boxShadow: Brand.depth(),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                context.tr('sudoku.play.title'),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                context.tr('sudoku.play.sub'),
                style: TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              for (final mode in PlayMode.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _Option(
                    mode: mode,
                    selected: _choice == mode,
                    palette: palette,
                    onTap: () => setState(() => _choice = mode),
                  ),
                ),
              const SizedBox(height: 6),
              PillButton(
                label: context.tr('sudoku.play.continue'),
                expand: true,
                onTap: () => Navigator.of(context).pop(_choice),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.mode,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  final PlayMode mode;
  final bool selected;
  final SudokuPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableCard(
      onTap: onTap,
      selected: selected,
      palette: palette,
      child: Row(
        children: <Widget>[
          Icon(
            selected
                ? Icons.radio_button_checked_rounded
                : Icons.radio_button_off_rounded,
            size: 22,
            color: selected ? palette.accent : palette.textSecondary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  context.tr(mode.labelKey),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  context.tr(mode.bodyKey),
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.35,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PressableCard extends StatelessWidget {
  const PressableCard({
    super.key,
    required this.onTap,
    required this.selected,
    required this.palette,
    required this.child,
  });

  final VoidCallback onTap;
  final bool selected;
  final SudokuPalette palette;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? palette.accent.withValues(alpha: palette.isDark ? 0.18 : 0.10)
              : palette.surfaceStrong,
          borderRadius: BorderRadius.circular(BrandShape.rMd),
          border: Border.all(
            color: selected ? palette.accent : palette.gridLine,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: child,
      ),
    );
  }
}
