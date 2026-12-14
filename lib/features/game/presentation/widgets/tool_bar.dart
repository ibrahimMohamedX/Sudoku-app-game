import 'package:flutter/material.dart';
import 'package:sudoku/core/core.dart';

import '../../../../shared/theme/brand.dart';
import '../../../../shared/theme/sudoku_palette.dart';
import '../../../../shared/widgets/press_scale.dart';
import '../../domain/session/game_state.dart';

/// Five quiet icon buttons on one white strip, instead of five raised cards
/// with captions. The captions live in the semantics labels.
class GameToolBar extends StatelessWidget {
  const GameToolBar({
    super.key,
    required this.state,
    required this.onUndo,
    required this.onRedo,
    required this.onErase,
    required this.onNotes,
    required this.onAutoNotes,
    required this.onHint,
  });

  final GameState state;
  final VoidCallback onUndo;
  final VoidCallback onRedo;
  final VoidCallback onErase;
  final VoidCallback onNotes;
  final VoidCallback onAutoNotes;
  final VoidCallback onHint;

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    final playing = state.isPlaying;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(BrandShape.rMd),
        border: Border.all(color: Brand.hairlineFor(palette.isDark)),
        boxShadow: Brand.lift(),
      ),
      child: Row(
        children: <Widget>[
          _Tool(
            icon: Icons.undo_rounded,
            label: context.tr('sudoku.tool.undo'),
            onTap: state.canUndo ? onUndo : null,
          ),
          _Tool(
            icon: Icons.redo_rounded,
            label: context.tr('sudoku.tool.redo'),
            onTap: state.canRedo ? onRedo : null,
          ),
          _Tool(
            icon: Icons.backspace_outlined,
            label: context.tr('sudoku.tool.erase'),
            onTap: playing ? onErase : null,
          ),
          _Tool(
            icon: state.notesMode ? Icons.edit_rounded : Icons.edit_outlined,
            label: context.tr('sudoku.tool.notes'),
            onTap: playing ? onNotes : null,
            onLongPress: playing ? onAutoNotes : null,
            active: state.notesMode,
          ),
          _Tool(
            icon: state.activeHint != null
                ? Icons.check_circle_rounded
                : Icons.lightbulb_outline_rounded,
            label: state.activeHint != null
                ? context.tr('sudoku.tool.apply')
                : context.tr('sudoku.tool.hint'),
            onTap: playing ? onHint : null,
            active: state.activeHint != null,
            badge: state.hintsUsed > 0 ? '${state.hintsUsed}' : null,
          ),
        ],
      ),
    );
  }
}

class _Tool extends StatelessWidget {
  const _Tool({
    required this.icon,
    required this.label,
    required this.onTap,
    this.onLongPress,
    this.active = false,
    this.badge,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool active;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    final enabled = onTap != null;
    return Expanded(
      child: GestureDetector(
        onLongPress: onLongPress,
        child: PressScale(
          onTap: onTap,
          semanticLabel: label,
          child: AnimatedOpacity(
            duration: BrandMotion.base,
            opacity: enabled ? 1 : 0.3,
            child: SizedBox(
              height: 44,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: <Widget>[
                  AnimatedContainer(
                    duration: BrandMotion.base,
                    curve: BrandMotion.enter,
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: active ? Brand.sweep : null,
                      color: active ? null : Colors.transparent,
                      borderRadius: BorderRadius.circular(BrandShape.rSm),
                    ),
                    child: Icon(
                      icon,
                      size: 22,
                      color: active ? Colors.white : palette.textPrimary,
                    ),
                  ),
                  if (badge != null)
                    PositionedDirectional(
                      top: 0,
                      end: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: palette.saffron,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          badge!,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: Brand.ink,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
