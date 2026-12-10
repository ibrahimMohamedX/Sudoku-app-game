import 'package:flutter/material.dart';

import '../theme/sudoku_palette.dart';
import 'press_scale.dart';

enum PillTone { primary, soft, outline }

class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.tone = PillTone.primary,
    this.expand = false,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final PillTone tone;
  final bool expand;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    final Color background = switch (tone) {
      PillTone.primary => palette.accent,
      PillTone.soft => palette.surfaceStrong,
      PillTone.outline => Colors.transparent,
    };
    final Color foreground = switch (tone) {
      PillTone.primary => palette.onAccent,
      _ => palette.textPrimary,
    };
    final enabled = onTap != null && !loading;
    return PressScale(
      onTap: enabled ? onTap : null,
      semanticLabel: label,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: onTap == null ? 0.45 : 1,
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 22),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(26),
            border: tone == PillTone.outline
                ? Border.all(color: palette.gridLine, width: 1.5)
                : null,
            boxShadow: tone == PillTone.primary
                ? <BoxShadow>[
                    BoxShadow(
                      color: palette.accent.withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (loading)
                SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: foreground,
                  ),
                )
              else if (icon != null)
                Icon(icon, size: 20, color: foreground),
              if (loading || icon != null) const SizedBox(width: 10),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
