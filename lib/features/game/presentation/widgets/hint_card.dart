import 'package:flutter/material.dart';
import 'package:sudoku/core/core.dart';

import '../../../../shared/theme/sudoku_palette.dart';
import '../../../../shared/widgets/pill_button.dart';
import '../../domain/session/hint_info.dart';
import 'hint_text.dart';

class HintCard extends StatelessWidget {
  const HintCard({
    super.key,
    required this.hint,
    required this.onApply,
    required this.onDismiss,
  });

  final HintInfo hint;
  final VoidCallback onApply;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    final text = HintTextBuilder.build(context, hint);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: palette.saffron.withValues(alpha: 0.7),
          width: 1.5,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: palette.shadow,
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: palette.saffron.withValues(alpha: 0.22),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.lightbulb_rounded,
              color: palette.saffron,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  text.title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  text.body,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.45,
                    color: palette.textSecondary,
                  ),
                ),
                if (text.extra != null) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    text.extra!,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.4,
                      fontStyle: FontStyle.italic,
                      color: palette.textSecondary.withValues(alpha: 0.85),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    SizedBox(
                      height: 40,
                      child: _MiniButton(
                        label: context.tr('sudoku.hint.reveal'),
                        onTap: onApply,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDismiss,
            tooltip: context.tr('app.close'),
            icon: Icon(
              Icons.close_rounded,
              size: 20,
              color: palette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniButton extends StatelessWidget {
  const _MiniButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      child: PillButton(label: label, onTap: onTap, tone: PillTone.primary),
    );
  }
}
