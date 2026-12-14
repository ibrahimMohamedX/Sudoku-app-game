import 'package:flutter/material.dart';
import 'package:sudoku/core/core.dart';

import '../../shared/theme/brand.dart';
import '../../shared/theme/sudoku_palette.dart';
import '../game/domain/settings/game_settings.dart';
import 'play_mode_ask.dart' show PressableCard;

/// Third first-launch question: how many mistakes the player allows. Stored as
/// the game setting, so it behaves exactly like the one in Settings.
Future<int?> showMistakeLimitAsk(BuildContext context) {
  return showDialog<int>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) => const MistakeLimitAsk(),
  );
}

class MistakeLimitAsk extends StatefulWidget {
  const MistakeLimitAsk({super.key});

  @override
  State<MistakeLimitAsk> createState() => _MistakeLimitAskState();
}

class _MistakeLimitAskState extends State<MistakeLimitAsk> {
  int _choice = 3;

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
                context.tr('sudoku.mistake.title'),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                context.tr('sudoku.mistake.sub'),
                style: TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              for (final option in GameSettings.mistakeLimitOptions)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: PressableCard(
                    onTap: () => setState(() => _choice = option),
                    selected: _choice == option,
                    palette: palette,
                    child: Row(
                      children: <Widget>[
                        Icon(
                          _choice == option
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_off_rounded,
                          size: 22,
                          color: _choice == option
                              ? palette.accent
                              : palette.textSecondary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            option == 0
                                ? context.tr('sudoku.settings.unlimited')
                                : '$option',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(_choice),
                  child: Text(context.tr('sudoku.play.continue')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Settings will not change the mistake limit without this.
Future<bool> confirmMistakeLimit(BuildContext context, int limit) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final palette = SudokuPalette.of(dialogContext);
      final value = limit == 0
          ? dialogContext.tr('sudoku.settings.unlimited')
          : '$limit';
      return AlertDialog(
        backgroundColor: palette.surface,
        title: Text(
          dialogContext.tr('sudoku.mistake.confirm.title'),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: palette.textPrimary,
          ),
        ),
        content: Text(
          dialogContext.tr(
            'sudoku.mistake.confirm.body',
            args: <String, Object?>{'limit': value},
          ),
          style: TextStyle(
            fontSize: 13.5,
            height: 1.45,
            color: palette.textSecondary,
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(dialogContext.tr('sudoku.mistake.confirm.cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(dialogContext.tr('sudoku.mistake.confirm.ok')),
          ),
        ],
      );
    },
  );
  return answer ?? false;
}
