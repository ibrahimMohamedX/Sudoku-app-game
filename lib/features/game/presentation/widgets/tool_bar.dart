import 'package:flutter/material.dart';
import 'package:sudoku/core/core.dart';

import '../../../../shared/theme/sudoku_design.dart';
import '../../../../shared/theme/sudoku_palette.dart';
import '../../../../shared/widgets/press_scale.dart';
import '../../domain/session/game_state.dart';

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
    final playing = state.isPlaying;
    return Row(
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
          badge: state.notesMode ? context.tr('sudoku.tool.on') : null,
        ),
        _Tool(
          icon: state.activeHint != null
              ? Icons.check_circle_outline_rounded
              : Icons.lightbulb_outline_rounded,
          label: state.activeHint != null
              ? context.tr('sudoku.tool.apply')
              : context.tr('sudoku.tool.hint'),
          onTap: playing ? onHint : null,
          active: state.activeHint != null,
          badge: state.hintsUsed > 0 ? '${state.hintsUsed}' : null,
        ),
      ],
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
    final foreground = active ? palette.onAccent : palette.textPrimary;
    return Expanded(
      child: GestureDetector(
        onLongPress: onLongPress,
        child: PressScale(
          onTap: onTap,
          semanticLabel: label,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 180),
            opacity: enabled ? 1 : 0.35,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: active ? palette.accent : palette.surface,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: palette.shadow,
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(icon, size: 24, color: foreground),
                    ),
                    if (badge != null)
                      PositionedDirectional(
                        top: -5,
                        end: -5,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: palette.saffron,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            badge!,
                            style: const TextStyle(
                              fontFamily: SudokuDesign.latinFont,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1F2547),
                              height: 1.2,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
